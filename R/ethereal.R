# =====================================================================
# R/ethereal.R — carregador da paleta Ethereal Science (copia canonica)
# Ethereal Science
# Versão 1.0 | 2026-12-20
#
# REPOSITÓRIO
# https://github.com/cabralffg/ethereal-science
#
# OBJETIVO
# Centralizar o uso das cores Ethereal Science em gráficos científicos
# produzidos com R e ggplot2.
#
# ORGANIZAÇÃO
# - PAL: inventário completo de cores do catálogo.
# - pal_cat(): paletas qualitativas.
# - pal_seq(): paletas sequenciais.
# - pal_div(): paletas divergentes.
# - tema_lab(): temas para publicação, visualização suave e escura.
# - escalas ggplot2 para volcano plots e gráficos categóricos.
#
# IMPORTANTE
# As paletas estão classificadas como candidatas não validadas.
# A inclusão de simulações de daltonismo, contraste e luminosidade
# não equivale a uma certificação de acessibilidade.
#
# COMO USAR
# Da pasta de um projeto irmao do repositorio:
#   source("../ethereal-science/R/ethereal.R")
# Da raiz do proprio repositorio:
#   source("R/ethereal.R")
#
# O script deve ser executado a partir da raiz do repositório.
# Dependência obrigatória: jsonlite
# Dependência opcional: ggplot2
# =====================================================================


# ---------------------------------------------------------------------
# 0. CONFIGURAÇÕES
# ---------------------------------------------------------------------

PALETA_VERSAO <- "1.0 (2026-12-20)"

if (!requireNamespace("jsonlite", quietly = TRUE)) {
 stop("Instale a dependência: install.packages('jsonlite')")
}


# ---------------------------------------------------------------------
# 1. LOCALIZAÇÃO DOS ARQUIVOS
# ---------------------------------------------------------------------

# O script procura o catálogo e as paletas a partir da raiz do
# repositório ou do diretório imediatamente superior.

.ethereal_root <- function() {
 
 candidatos <- c(
  getwd(),
  dirname(getwd()),
  # o repositorio costuma ser irmao da pasta do projeto:
  #   claude-science/posdoc  ->  claude-science/ethereal-science
  file.path(getwd(), "ethereal-science"),
  file.path(dirname(getwd()), "ethereal-science"),
  file.path(dirname(dirname(getwd())), "ethereal-science"),
  # escapes manuais, se o repositorio estiver em outro lugar
  getOption("ethereal.root", default = NA_character_),
  Sys.getenv("ETHEREAL_ROOT", unset = NA_character_)
 )
 candidatos <- candidatos[!is.na(candidatos) & nzchar(candidatos)]
 
 encontrados <- candidatos[
  file.exists(file.path(candidatos, "catalogue", "colours.json"))
 ]
 
 if (length(encontrados) == 0) {
  stop(
   "Não foi possível localizar catalogue/colours.json.\n",
   "Execute o script a partir da raiz do repositório Ethereal Science."
  )
 }
 
 normalizePath(encontrados[1])
}

ETHEREAL_ROOT <- .ethereal_root()

CATALOGUE_FILE <- file.path(
 ETHEREAL_ROOT,
 "catalogue",
 "colours.json"
)

PALETTE_DIR <- file.path(
 ETHEREAL_ROOT,
 "palettes"
)


# ---------------------------------------------------------------------
# 2. INVENTÁRIO COMPLETO DE CORES
# ---------------------------------------------------------------------

# Os nomes são carregados a partir do catálogo oficial.
# Identificadores duplicados foram preservados no JSON com sufixos
# próprios, evitando que uma cor sobrescreva a outra.

.catalogue <- jsonlite::fromJSON(
 CATALOGUE_FILE,
 simplifyVector = FALSE
)

PAL <- stats::setNames(
 vapply(
  .catalogue$colours,
  function(x) toupper(x$hex),
  character(1)
 ),
 vapply(
  .catalogue$colours,
  function(x) x$id,
  character(1)
 )
)

# Validação básica dos HEX.

.hex_valido <- grepl(
 "^#[A-F0-9]{6}$",
 PAL
)

if (!all(.hex_valido)) {
 stop(
  "O catálogo contém valores HEX inválidos: ",
  paste(names(PAL)[!.hex_valido], collapse = ", ")
 )
}

# Não modificar silenciosamente o inventário original.
# PAL mantém todos os registros presentes no catálogo.


# ---------------------------------------------------------------------
# 3. PAPÉIS CROMÁTICOS PADRÃO
# ---------------------------------------------------------------------

# Estes papéis são defaults para gráficos de expressão diferencial.
# Podem ser modificados conforme o contexto biológico e estatístico.

COR_UP     <- unname(PAL["malve_orchid"])
COR_DOWN   <- unname(PAL["azul_tinta"])
COR_NS     <- unname(PAL["cinza_neutro"])
COR_NEUTRA <- unname(PAL["neutro_claro"])
COR_ALERTA <- unname(PAL["cranberry"])

# Formas redundantes para gráficos com categorias.
# A forma deve complementar a cor, não substituí-la.

FORMA_UP   <- 24
FORMA_DOWN <- 25
FORMA_NS   <- 21


# ---------------------------------------------------------------------
# 4. CARREGAMENTO DAS PALETAS OFICIAIS
# ---------------------------------------------------------------------

.ethereal_palette <- function(tipo, nome) {
 
 arquivo <- file.path(
  PALETTE_DIR,
  tipo,
  paste0(nome, ".json")
 )
 
 if (!file.exists(arquivo)) {
  stop(
   "Paleta não encontrada: ",
   tipo, "/", nome, ".json"
  )
 }
 
 dados <- jsonlite::fromJSON(
  arquivo,
  simplifyVector = TRUE
 )
 
 if (!identical(dados$type, tipo)) {
  stop("O tipo declarado no arquivo não corresponde ao diretório.")
 }
 
 if (identical(dados$status, "candidate_unvalidated")) {
  warning(
   "A paleta '", dados$name,
   "' ainda não foi validada quanto à acessibilidade.",
   call. = FALSE
  )
 }
 
 dados
}


# ---------------------------------------------------------------------
# 5. PALETAS QUALITATIVAS
# ---------------------------------------------------------------------

# Famílias disponíveis:
# glacier, orchid, sage, earth, winter
#
# Estas paletas foram propostas para categorias discretas.
# O número de cores não representa uma garantia de distinção
# em todas as condições de visão.

pal_cat <- function(
  n,
  familia = "glacier"
) {
 
 if (length(n) != 1 || is.na(n) || n < 1 || n != as.integer(n)) {
  stop("'n' deve ser um número inteiro positivo.")
 }
 
 dados <- .ethereal_palette(
  "qualitative",
  familia
 )
 
 cores <- dados$colors
 
 if (n > length(cores)) {
  stop(
   "A paleta ", familia,
   " contém apenas ", length(cores),
   " cores. Solicitação: ", n, ".\n",
   "Considere outra família ou utilize formas, símbolos e rótulos."
  )
 }
 
 unname(cores[seq_len(n)])
}


# ---------------------------------------------------------------------
# 6. PALETAS SEQUENCIAIS
# ---------------------------------------------------------------------

# Famílias disponíveis:
# glacier, orchid, sage, earth, winter
#
# A interpolação é feita com colorRampPalette.
# Para aplicações quantitativas exigentes, a ordem perceptual
# deve ser verificada nos relatórios de acessibilidade.

pal_seq <- function(
  n = 256,
  familia = "glacier"
) {
 
 if (length(n) != 1 || is.na(n) || n < 2) {
  stop("'n' deve ser um número inteiro igual ou superior a 2.")
 }
 
 dados <- .ethereal_palette(
  "sequential",
  familia
 )
 
 grDevices::colorRampPalette(
  dados$colors
 )(as.integer(n))
}


# ---------------------------------------------------------------------
# 7. PALETAS DIVERGENTES
# ---------------------------------------------------------------------

# Famílias disponíveis:
# glacier-orchid
# blue-rose
# sage-coral
# earth-orchid
# winter-lavender
#
# O ponto médio deve representar o valor de referência:
# zero, ausência de efeito ou outro valor de interesse.

pal_div <- function(
  n = 256,
  familia = "blue-rose"
) {
 
 if (length(n) != 1 || is.na(n) || n < 2) {
  stop("'n' deve ser um número inteiro igual ou superior a 2.")
 }
 
 dados <- .ethereal_palette(
  "divergent",
  familia
 )
 
 grDevices::colorRampPalette(
  dados$colors
 )(as.integer(n))
}


# ---------------------------------------------------------------------
# 8. ESCALAS PARA VOLCANO PLOTS
# ---------------------------------------------------------------------

.precisa_ggplot <- function() {
 
 if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Instale ggplot2: install.packages('ggplot2')")
 }
}


escala_cor_updown <- function(
  rotulos = c(Up = "Up", Down = "Down", NS = "NS"),
  ...
) {
 
 .precisa_ggplot()
 
 valores <- stats::setNames(
  c(COR_UP, COR_DOWN, COR_NS),
  unname(rotulos)
 )
 
 ggplot2::scale_color_manual(
  values = valores,
  ...
 )
}


escala_forma_updown <- function(
  rotulos = c(Up = "Up", Down = "Down", NS = "NS"),
  ...
) {
 
 .precisa_ggplot()
 
 valores <- stats::setNames(
  c(FORMA_UP, FORMA_DOWN, FORMA_NS),
  unname(rotulos)
 )
 
 ggplot2::scale_shape_manual(
  values = valores,
  ...
 )
}


# ---------------------------------------------------------------------
# 9. ESCALAS GERAIS ETHEREAL PARA GGPLOT2
# ---------------------------------------------------------------------

escala_ethereal_cat <- function(
  familia = "glacier",
  n,
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_color_manual(
  values = pal_cat(n, familia),
  ...
 )
}


escala_ethereal_fill <- function(
  familia = "glacier",
  n,
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_fill_manual(
  values = pal_cat(n, familia),
  ...
 )
}


escala_ethereal_seq <- function(
  familia = "glacier",
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_color_gradientn(
  colors = pal_seq(256, familia),
  ...
 )
}


escala_ethereal_seq_fill <- function(
  familia = "glacier",
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_fill_gradientn(
  colors = pal_seq(256, familia),
  ...
 )
}


escala_ethereal_div <- function(
  familia = "blue-rose",
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_color_gradient2(
  low = pal_div(101, familia)[1],
  mid = pal_div(101, familia)[51],
  high = pal_div(101, familia)[101],
  midpoint = 0,
  ...
 )
}


escala_ethereal_div_fill <- function(
  familia = "blue-rose",
  ...
) {
 
 .precisa_ggplot()
 
 ggplot2::scale_fill_gradient2(
  low = pal_div(101, familia)[1],
  mid = pal_div(101, familia)[51],
  high = pal_div(101, familia)[101],
  midpoint = 0,
  ...
 )
}


# ---------------------------------------------------------------------
# 10. TEMAS ETHEREAL
# ---------------------------------------------------------------------

tema_lab <- function(
  base_size = 12,
  fundo = c("publicacao", "suave", "escuro")
) {
 
 .precisa_ggplot()
 
 fundo <- match.arg(fundo)
 
 cfg <- switch(
  fundo,
  
  publicacao = list(
   bg = "#FFFFFF",
   txt = "#393B47",
   gr = "#DDDCE4"
  ),
  
  suave = list(
   bg = "#F6F2F7",
   txt = "#393B47",
   gr = "#DDDCE4"
  ),
  
  escuro = list(
   bg = "#2D3A47",
   txt = "#F1E8F0",
   gr = "#53616D"
  )
 )
 
 ggplot2::theme_minimal(
  base_size = base_size
 ) +
  
  ggplot2::theme(
   
   plot.background = ggplot2::element_rect(
    fill = cfg$bg,
    colour = NA
   ),
   
   panel.background = ggplot2::element_rect(
    fill = cfg$bg,
    colour = NA
   ),
   
   legend.background = ggplot2::element_rect(
    fill = cfg$bg,
    colour = NA
   ),
   
   text = ggplot2::element_text(
    colour = cfg$txt
   ),
   
   axis.text = ggplot2::element_text(
    colour = cfg$txt
   ),
   
   axis.title = ggplot2::element_text(
    colour = cfg$txt
   ),
   
   panel.grid.major = ggplot2::element_line(
    colour = cfg$gr,
    linewidth = 0.3
   ),
   
   panel.grid.minor = ggplot2::element_blank(),
   
   plot.title = ggplot2::element_text(
    hjust = 0,
    face = "plain"
   ),
   
   plot.subtitle = ggplot2::element_text(
    colour = cfg$txt
   ),
   
   legend.key = ggplot2::element_blank(),
   
   legend.position = "bottom"
  )
}


# ---------------------------------------------------------------------
# 11. VISUALIZAÇÃO DO INVENTÁRIO
# ---------------------------------------------------------------------

paleta_conferir <- function(
  ordenar = FALSE,
  tamanho = 0.65
) {
 
 cores <- PAL
 
 if (ordenar) {
  cores <- cores[order(names(cores))]
 }
 
 n <- length(cores)
 
 op <- graphics::par(
  no.readonly = TRUE
 )
 
 on.exit(
  graphics::par(op)
 )
 
 graphics::par(
  mar = c(9, 4, 3, 1)
 )
 
 graphics::barplot(
  rep(1, n),
  col = unname(cores),
  names.arg = names(cores),
  las = 2,
  border = NA,
  axes = FALSE,
  cex.names = tamanho,
  main = paste(
   "Ethereal Science —",
   n,
   "cores"
  )
 )
 
 invisible(cores)
}




# ---------------------------------------------------------------------
# 13. RESUMO DA CONFIGURAÇÃO
# ---------------------------------------------------------------------

paleta_info <- function() {
 
 cat(
  "\nEthereal Science\n",
  "Versão:", PALETA_VERSAO, "\n",
  "Raiz:", ETHEREAL_ROOT, "\n",
  "Cores no catálogo:", length(PAL), "\n\n",
  "Papéis cromáticos padrão:\n",
  "UP:     ", COR_UP, "\n",
  "DOWN:   ", COR_DOWN, "\n",
  "NS:     ", COR_NS, "\n",
  "NEUTRA: ", COR_NEUTRA, "\n",
  "ALERTA: ", COR_ALERTA, "\n\n",
  sep = ""
 )
 
 invisible(
  list(
   version = PALETA_VERSAO,
   colours = PAL,
   roles = c(
    UP = COR_UP,
    DOWN = COR_DOWN,
    NS = COR_NS,
    NEUTRA = COR_NEUTRA,
    ALERTA = COR_ALERTA
   )
  )
 )
}


# ---------------------------------------------------------------------
# FIM
# ---------------------------------------------------------------------

message(
 "Ethereal Science carregada: ",
 length(PAL),
 " cores disponíveis."
)
