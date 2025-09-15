# Instalação dos pacotes necessários para o projeto
# Nota: execute este comando apenas uma vez.
# Carregamento das bibliotecas para a sessão atual do R
library(sf)
library(geobr)
library(dplyr)
library(leaflet)
library(plotly)
library(readxl)
library(RColorBrewer)
library(readxl)

# Baixar os dados geoespaciais dos municípios do Rio Grande do Sul para o ano de 2020
rs_municipios_sf <- read_municipality(code_muni = "RS", year = 2020)
head(rs_municipios_sf)

pib_rs_2021 <- read.csv2("espacial/trab1/pib_municipios.csv", sep = ';')
head(pib_rs_2021)
pib_rs_2021 <- pib_rs_2021[1:11]

rs_mapa_dados <- left_join(rs_municipios_sf, pib_rs_2021, by = "code_muni")
head(rs_mapa_dados)

# 1. Criação da Paleta de Cores
# A função colorNumeric mapeia um intervalo de valores contínuos (PIB per capita)
# para uma paleta de cores. "YlOrRd" é uma paleta sequencial que vai do amarelo ao vermelho.
paleta_cores <- colorNumeric(
  palette = "YlOrRd",
  domain = rs_mapa_dados$pib_percapta
)

# 2. Criação dos Rótulos (Labels) para Interatividade
# Estes rótulos aparecerão quando o usuário passar o mouse sobre um município.
# Usamos HTML para formatar o texto de forma clara.
rotulos <- sprintf(
  "<strong>%s</strong><br/>PIB per capita: R$ %s",
  rs_mapa_dados$name_muni,
  format(rs_mapa_dados$pib_percapta, big.mark = ".", decimal.mark = ",", nsmall = 2)
) %>% lapply(htmltools::HTML)

# 3. Construção do Mapa
mapa_leaflet <- leaflet(data = rs_mapa_dados) %>%
  # Adiciona o mapa de fundo (basemap) do OpenStreetMap
  addTiles() %>%

  # Adiciona os polígonos dos municípios
  addPolygons(
    fillColor = ~paleta_cores(pib_percapta), # Cor de preenchimento baseada na paleta
    weight = 1,                               # Espessura da borda do polígono
    opacity = 1,                              # Opacidade da borda
    color = "white",                          # Cor da borda
    dashArray = "3",                          # Estilo da borda (tracejado)
    fillOpacity = 0.7,                        # Opacidade do preenchimento

    # Opções de destaque ao passar o mouse
    highlightOptions = highlightOptions(
      weight = 3,
      color = "#666",
      dashArray = "",
      fillOpacity = 0.7,
      bringToFront = TRUE
    ),

    # Adiciona os rótulos de hover
    label = rotulos,
    labelOptions = labelOptions(
      style = list("font-weight" = "normal", padding = "3px 8px"),
      textsize = "15px",
      direction = "auto"
    )
  ) %>%

  # 4. Adiciona a Legenda
  # A legenda explica a relação entre as cores e os valores do PIB per capita.
  addLegend(
    pal = paleta_cores,
    values = ~pib_percapta,
    opacity = 0.7,
    title = "PIB per Capita (R$)",
    position = "bottomright"
  )

# Exibe o mapa interativo
mapa_leaflet



# Criar um texto de hover para exibir informações formatadas
rs_mapa_dados <- rs_mapa_dados %>%
  mutate(texto_hover = paste0(
    "Município: ", name_muni, "<br>",
    "PIB per capita: R$ ", format(pib_percapta, big.mark = ".", decimal.mark = ",", nsmall = 2)
  ))

# Criar o mapa coroplético diretamente a partir do objeto sf
mapa_plotly_sf <- plot_ly(
  rs_mapa_dados,
  split = ~name_muni,          # Define cada município como uma 'trace' separada
  color = ~pib_percapta,     # Mapeia a cor para a variável PIB per capita
  colors = "YlOrRd",           # Define a paleta de cores
  text = ~texto_hover,         # Define o texto que aparece no hover
  hoveron = "fills",           # Ativa o hover sobre as áreas preenchidas
  hoverinfo = "text",          # Mostra apenas o texto customizado no hover
  showlegend = FALSE           # Oculta a legenda (uma para cada município)
) %>%
  colorbar(title = "PIB per Capita (R$)") %>% # Adiciona uma barra de cores
  layout(
    title = "PIB per Capita dos Municípios do Rio Grande do Sul (2021)"
  )

# Exibe o mapa
mapa_plotly_sf

library(htmlwidgets)

# Supondo que seu mapa já foi criado e está na variável 'meu_mapa_leaflet'
# Ex: meu_mapa_leaflet <- leaflet() %>% addTiles() %>% ...

# Salve o widget em um arquivo HTML
saveWidget(mapa_leaflet,
           file = "mapa_pib_rs.html",
           selfcontained = TRUE)
