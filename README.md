# Projeto de Dados Geográficos — Acidentes de Trânsito nos EUA

## Integrantes

- Leonardo Caloni Munduruca - 23.01328-0
- Henrique Ricardo Akamoto - 23.95010-2
- João Victor de Oliveira Borges - 23.00186-0

## Descrição

Análise geoespacial de acidentes de trânsito nos Estados Unidos, utilizando dados do Kaggle com coordenadas geográficas. O projeto coleta e armazena os dados no **DuckDB** e, em seguida, realiza uma análise espacial dos *hotspots* de acidentes graves usando **GeoPandas**, indexação hexagonal **H3** (Uber) e mapas interativos.

A análise responde à pergunta:

> **Onde estão os hotspots de acidentes graves nos EUA e quão concentrada é a severidade no espaço?**

**Dataset:** [Accidents in US — Kaggle](https://www.kaggle.com/datasets/dybuao/accidents-in-us)

---

## Estrutura do Projeto

```
.
├── coleta.ipynb              # Notebook: download, limpeza e carga no banco
├── analise.ipynb             # Notebook: análise geoespacial dos hotspots (GeoPandas + H3)
├── init.sql                  # Referência SQL comentada (DuckDB)
├── data/
│   ├── accidents_sample.json # Amostra de 5.000 registros (dados usados na análise)
│   ├── fig_estados_taxa.png  # Taxa de gravidade por estado (gerado pelo analise.ipynb)
│   ├── mapa_h3_risco.html    # Choropleth de hexágonos H3 por taxa de gravidade
│   ├── mapa_estados.html     # Choropleth por estado (.explore)
│   └── mapa_pydeck.html      # Densidade 3D com pydeck/deck.gl
└── README.md
```

> Os arquivos `data/accidents.duckdb` e `data/accidents_clean.csv` **não** acompanham o projeto: são gerados localmente ao rodar o `coleta.ipynb` (ver "Arquivos da entrega" abaixo). A análise não depende deles — ela roda direto do `accidents_sample.json`.

---

## Ferramentas Utilizadas

| Ferramenta       | Uso                                        |
| ---------------- | ------------------------------------------ |
| Python           | Linguagem principal                        |
| Jupyter Notebook | Execução dos notebooks                     |
| pandas           | Manipulação de dados                       |
| duckdb           | Coleta, armazenamento e leitura dos dados  |
| geopandas        | Operações espaciais (pontos e regiões)     |
| h3               | Indexação hexagonal Uber H3                |
| folium           | Mapas interativos (choropleth)             |
| pydeck (deck.gl) | Mapa 3D de densidade                       |
| mapclassify      | Classificação de cores em choropleth       |
| matplotlib       | Gráficos estáticos                         |
| kaggle (CLI)     | Download do dataset                        |

---

## Como Executar

### Pré-requisitos

1. **Python 3.10+** instalado
2. **Conta no Kaggle** com API token configurado (apenas para o notebook de coleta)

### Passo 1 — Executar o notebook de coleta

Instale as dependências da coleta:

```bash
pip install kaggle pandas duckdb
```

Configure a Kaggle API:

1. Acesse https://www.kaggle.com/settings
2. Clique em **API → Create New API Token**
3. Crie um arquivo `.env` na raiz do projeto com:

```env
KAGGLE_USERNAME=seu_usuario
KAGGLE_KEY=sua_chave
```

Execute o notebook:

```bash
jupyter notebook coleta.ipynb
```

Rodando todas as células em ordem, este notebook irá:

- Baixar o dataset do Kaggle
- Limpar e filtrar os dados
- Gerar a amostra `data/accidents_sample.json`
- Criar o banco `data/accidents.duckdb` com a tabela `accidents`
- Criar índices analíticos

### Passo 2 — Executar o notebook de análise

Instale as dependências geoespaciais:

```bash
pip install pandas duckdb geopandas h3 folium pydeck mapclassify matplotlib
```

Execute o notebook:

```bash
jupyter notebook analise.ipynb
```

Rodando todas as células em ordem, este notebook irá:

- Carregar os dados via **DuckDB** a partir de `data/accidents_sample.json` (não depende do banco completo)
- Converter os acidentes em pontos geográficos com **GeoPandas** (`EPSG:4326`)
- Calcular a taxa de acidentes graves por estado e gerar um gráfico (`data/fig_estados_taxa.png`)
- Indexar os acidentes em células hexagonais **H3** e calcular o risco por célula
- Aplicar a operação `dissolve` do GeoPandas para delimitar zonas de alto risco
- Gerar três mapas interativos: choropleth H3 (`data/mapa_h3_risco.html`), choropleth por estado (`data/mapa_estados.html`) e densidade 3D com pydeck (`data/mapa_pydeck.html`)
- Quantificar a concentração espacial da gravidade e apresentar a conclusão

> Observação: o passo do choropleth por estado baixa um GeoJSON público de fronteiras dos EUA. Se estiver sem internet, esse mapa é pulado automaticamente e o restante da análise (H3) roda normalmente.

---

## Conectando ao DuckDB

```python
import duckdb

# Ler a amostra JSON diretamente (usado na análise)
con = duckdb.connect()
df = con.execute("SELECT * FROM read_json_auto('data/accidents_sample.json')").df()

# Ou conectar ao banco completo gerado pela coleta
con = duckdb.connect('data/accidents.duckdb', read_only=True)
df = con.execute("SELECT * FROM accidents LIMIT 10").df()
con.close()
```

---

## Arquivos da entrega

- `data/accidents_sample.json` — arquivo JSON com a amostra dos dados coletados (dados usados na análise).
- `coleta.ipynb` — notebook da coleta dos dados: download, limpeza, criação do JSON amostra e geração do banco DuckDB.
- `analise.ipynb` — notebook da análise dos dados: análise geoespacial dos hotspots de acidentes graves com GeoPandas e H3, os mapas-resultado e a conclusão.
- `README.md` — descrição das ferramentas usadas e passo a passo de execução de cada parte do projeto.

Os arquivos grandes gerados durante a execução (`data/*.csv`, `data/accidents.duckdb`) ficam fora do Git porque são artefatos recriados localmente. O mesmo vale para `.env`, que guarda as credenciais do Kaggle.

---

## Conclusão da Análise

A análise geoespacial **quantifica** a concentração espacial dos acidentes: a gravidade dos acidentes nos EUA **não se distribui de forma uniforme no território**.

- **Concentração geográfica forte:** apenas 10% das células hexagonais H3 mais críticas concentram cerca de **37,5% de todos os acidentes graves** da amostra. Poucas regiões respondem por uma parcela desproporcional da gravidade.
- **Zonas de alto risco bem definidas:** as células classificadas como "alto risco" (taxa de gravidade acima de 2x a média nacional) têm taxa de acidentes graves de ~53%, contra ~19% nas demais.
- **H3 supera a divisão política:** por agrupar eventos por proximidade real e não por fronteiras administrativas, a indexação hexagonal revelou hotspots que cruzam limites de estado e cidade — exatamente a vantagem dos hexágonos discutida em aula.

**Informação importante:** os hotspots de acidentes graves são espacialmente concentrados e identificáveis com indexação H3. Esse mapeamento permite priorizar fiscalização, sinalização e melhorias de infraestrutura nas zonas de maior risco relativo, entregando valor prático a partir dos dados coletados.

*Limitação:* a análise usa a amostra de 5.000 registros versionada no repositório. Com o banco DuckDB completo (gerado pelo `coleta.ipynb`), os mesmos passos rodam sobre a base inteira, refinando as taxas por célula.

---

## Fonte dos Dados

> Kaggle: https://www.kaggle.com/datasets/dybuao/accidents-in-us
> Dataset de acidentes de trânsito dos EUA com coordenadas geográficas, severidade, condições climáticas e fatores de infraestrutura viária.