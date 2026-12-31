-- Observação: A base bruta utilizada no projeto já chegou pré-tratada na ingestão.
-- Este script mantém rotinas de qualidade, padronização e deduplicação segura (idempotentes).

-- 1. View auxiliar de geolocalização deduplicada por prefixo de CEP (evita multiplicação em JOINs)
CREATE OR REPLACE VIEW vw_geolocation_clean AS
SELECT
	geolocation_zip_code_prefix,
	AVG(geolocation_lat) AS geolocation_lat,
	AVG(geolocation_lng) AS geolocation_lng,
	MODE() WITHIN GROUP (ORDER BY LOWER(TRIM(geolocation_city))) AS geolocation_city,
	MODE() WITHIN GROUP (ORDER BY UPPER(TRIM(geolocation_state))) AS geolocation_state
FROM geolocation
GROUP BY geolocation_zip_code_prefix;

-- 2. Auditoria rápida de integridade / anomalias (executar sob demanda)
SELECT
	(SELECT COUNT(*) FROM orders WHERE customer_id IS NULL) AS pedidos_sem_cliente,
	(SELECT COUNT(*) FROM order_items WHERE price < 0 OR freight_value < 0) AS itens_valores_negativos,
	(SELECT COUNT(*) FROM order_payments WHERE payment_value < 0) AS pagamentos_negativos,
	(SELECT COUNT(*) FROM order_reviews WHERE review_score NOT BETWEEN 1 AND 5) AS notas_fora_escala;
