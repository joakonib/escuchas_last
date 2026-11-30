# Ráfagas de Kleinberg (2003): temporadas en que un artista suena mucho más seguido que de costumbre.
# Lo usan el reporte general (Temporadas de obsesión) y el mensual (Obsesiones del mes)

#### dos estados (s = 2, gamma = 1) sobre los días con escucha; el estado de cada día se elige con Viterbi.
#### Devuelve 1 (ritmo normal) o 2 (ráfaga) para cada día, o NULL si hay menos de 6 días
kleinberg <- function(dias, s = 2, gamma = 1) {
  x <- diff(dias)
  n <- length(x)
  if (n < 5) return(NULL)
  tasa <- c(1, s) * n / sum(x)
  costo <- sapply(tasa, function(r) -(log(r) - r * x))
  sube <- gamma * log(n)
  acum <- matrix(Inf, n, 2); desde <- matrix(1L, n, 2)
  acum[1, ] <- costo[1, ] + c(0, sube)
  for (k in 2:n) {
    a0 <- c(acum[k - 1, 1], acum[k - 1, 2])
    a1 <- c(acum[k - 1, 1] + sube, acum[k - 1, 2])
    acum[k, ] <- c(min(a0), min(a1)) + costo[k, ]
    desde[k, ] <- c(which.min(a0), which.min(a1))
  }
  estado <- integer(n); estado[n] <- which.min(acum[n, ])
  for (k in n:2) estado[k - 1] <- desde[k, estado[k]]
  c(estado[1], estado)
}
