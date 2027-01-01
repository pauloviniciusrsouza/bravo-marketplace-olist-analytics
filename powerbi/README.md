# Arquivos do Power BI — Bravo Marketplace

Como os arquivos ultrapassam o limite de upload direto do GitHub (25 MB), ambos estão hospedados no Google Drive:

- **Template editável (`.pbit` — ~28 MB):** [Baixar no Google Drive](https://drive.google.com/file/d/1C4bJqDmPPC1n7Gmai3GqCXlK3TM32ncb) — contém modelo, medidas DAX, Power Query e visuais, sem os dados carregados.
- **Arquivo completo (`.pbix` — ~83 MB):** [Baixar no Google Drive](https://drive.google.com/file/d/1XDV50jQF1IFF8VSOMMAba6pj1lCoTjEQ) — contém o dashboard completo com os dados já carregados.

> **Nota técnica:** As *views* analíticas permanecem documentadas e disponíveis na camada SQL (`sql/03_views_star_schema.sql`) como referência de modelagem. No arquivo `.pbix`, as *views* não utilizadas diretamente pelo relatório foram removidas do modelo importado durante a otimização, mantendo apenas as tabelas e estruturas necessárias para garantir a responsividade dinâmica aos filtros no Power BI.

> **Atualizações:** os arquivos acima refletem a versão enviada em **29/12/2026** e a seção de *Changelog* pode não conter alterações posteriores. Para conferir sempre a versão mais recente, acesse o [Dashboard Interativo online](https://app.powerbi.com/view?r=eyJrIjoiOWVhMTdiNjgtN2FkZC00YzhhLWE1YTQtM2NjNzRlZTcxOTMyIiwidCI6IjliODhkOWRhLWYxN2QtNDgyYy1hZmQxLTU0M2IwYTMyYmI4MyJ9&pageName=97bafde0ce0154e9697a).
