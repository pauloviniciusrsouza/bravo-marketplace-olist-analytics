-- Views analíticas alinhadas ao dicionário de dados e aos wireframes do Bravo Marketplace

-- 1. Visão Executiva (1 linha por pedido, sem inflar faturamento por múltiplos pagamentos/itens)
CREATE OR REPLACE VIEW vw_executive_overview AS
WITH itens_agg AS (
	SELECT
		order_id,
		COALESCE(SUM(price), 0) AS faturamento_produtos,
		COALESCE(SUM(freight_value), 0) AS frete_total
	FROM order_items
	GROUP BY order_id
),
avaliacoes_agg AS (
	SELECT
		order_id,
		AVG(review_score::NUMERIC) AS review_score_medio
	FROM order_reviews
	GROUP BY order_id
)
SELECT
	o.order_id,
	o.customer_id,
	c.customer_unique_id,
	c.customer_state,
	o.order_status,
	o.order_purchase_timestamp,
	COALESCE(ia.faturamento_produtos, 0) AS faturamento,
	COALESCE(ia.frete_total, 0) AS frete_total,
	av.review_score_medio,
	CASE
		WHEN o.order_status = 'delivered'
		 AND o.order_delivered_customer_date IS NOT NULL
		 AND o.order_estimated_delivery_date IS NOT NULL
		 AND o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN 1
		ELSE 0
	END AS entrega_no_prazo_flag
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN itens_agg ia ON o.order_id = ia.order_id
LEFT JOIN avaliacoes_agg av ON o.order_id = av.order_id;

-- 2. Visão Produtos
CREATE OR REPLACE VIEW vw_products_performance AS
SELECT
	i.order_id,
	i.order_item_id,
	i.product_id,
	COALESCE(NULLIF(TRIM(p.product_category_name), ''), 'desconhecido') AS product_category_name,
	i.price,
	i.freight_value,
	o.order_status,
	o.order_purchase_timestamp,
	DATE_TRUNC('month', o.order_purchase_timestamp) AS mes_ano
FROM order_items i
JOIN products p ON i.product_id = p.product_id
JOIN orders o ON i.order_id = o.order_id;

-- 3. Visão Financeira (meios de pagamento e perdas por cancelamento/indisponibilidade)
CREATE OR REPLACE VIEW vw_financial_payments AS
SELECT
	p.order_id,
	p.payment_sequential,
	p.payment_type,
	p.payment_installments,
	p.payment_value,
	o.order_status,
	o.order_purchase_timestamp,
	CASE
		WHEN o.order_status IN ('canceled', 'unavailable') THEN p.payment_value
		ELSE 0
	END AS valor_perdido_cancelado
FROM order_payments p
JOIN orders o ON p.order_id = o.order_id;

-- 4. Visão Clientes (recorrência por customer_unique_id e CSAT)
CREATE OR REPLACE VIEW vw_customers_overview AS
WITH pedidos_por_cliente AS (
	SELECT
		c.customer_unique_id,
		COUNT(DISTINCT o.order_id) AS total_pedidos
	FROM orders o
	JOIN customers c ON o.customer_id = c.customer_id
	GROUP BY c.customer_unique_id
)
SELECT
	o.order_id,
	c.customer_id,
	c.customer_unique_id,
	c.customer_state,
	c.customer_city,
	o.order_status,
	o.order_purchase_timestamp,
	ppc.total_pedidos AS total_pedidos_cliente,
	CASE WHEN ppc.total_pedidos >= 2 THEN 1 ELSE 0 END AS cliente_recorrente_flag,
	r.review_score,
	CASE WHEN r.review_score >= 4 THEN 1 ELSE 0 END AS csat_positivo_flag
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN pedidos_por_cliente ppc ON c.customer_unique_id = ppc.customer_unique_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id;

-- 5. Visão Logística
CREATE OR REPLACE VIEW vw_logistics_performance AS
SELECT
	o.order_id,
	o.customer_id,
	c.customer_state,
	o.order_status,
	o.order_purchase_timestamp,
	o.order_delivered_customer_date,
	o.order_estimated_delivery_date,
	CASE
		WHEN o.order_status = 'delivered'
		 AND o.order_delivered_customer_date > o.order_estimated_delivery_date
		THEN ROUND(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_estimated_delivery_date)) / 86400.0, 2)
		ELSE 0
	END AS dias_de_atraso,
	CASE
		WHEN o.order_status = 'delivered'
		 AND o.order_delivered_customer_date IS NOT NULL
		 AND o.order_purchase_timestamp IS NOT NULL
		THEN ROUND(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400.0, 2)
	END AS tempo_total_entrega_dias,
	CASE
		WHEN o.order_status = 'delivered'
		 AND o.order_delivered_customer_date <= o.order_estimated_delivery_date THEN 1
		ELSE 0
	END AS entrega_no_prazo_flag,
	r.review_score,
	r.review_comment_message,
	CASE
		WHEN r.review_comment_message ILIKE '%entrega%'
		  OR r.review_comment_message ILIKE '%prazo%'
		  OR r.review_comment_message ILIKE '%atraso%'
		  OR r.review_comment_message ILIKE '%correios%'
		  OR r.review_comment_message ILIKE '%transportadora%'
		  OR r.review_comment_message ILIKE '%entregue%' THEN 1
		ELSE 0
	END AS comentario_sobre_entrega_flag
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id;
