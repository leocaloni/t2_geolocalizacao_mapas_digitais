
-- Estrutura da tabela (criada automaticamente pelo coleta.ipynb)

 CREATE OR REPLACE TABLE accidents AS
     SELECT
         *,
         ST_Point(start_lng, start_lat) AS geometry
     FROM read_csv_auto('data/accidents_clean.csv');

 CREATE INDEX IF NOT EXISTS idx_state    ON accidents (state);
 CREATE INDEX IF NOT EXISTS idx_severity ON accidents (severity);
 CREATE INDEX IF NOT EXISTS idx_time     ON accidents (start_time);