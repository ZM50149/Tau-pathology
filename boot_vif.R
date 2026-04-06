boot_vif <- function(data, vars, B = 2000) {
  res <- replicate(B, {
    idx <- sample(seq_len(nrow(data)), replace = TRUE)
    d <- data[idx, , drop = FALSE]
    
    sapply(vars, function(v) {
      others <- setdiff(vars, v)
      fit <- lm(as.formula(paste(v, "~", paste(others, collapse = " + "))), data = d)
      r2 <- summary(fit)$r.squared
      1 / (1 - r2)
    })
  })
  
  res <- t(res)
  
  out <- data.frame(
    variable = vars,
    VIF = colMeans(res, na.rm = TRUE),
    CI_low = apply(res, 2, quantile, 0.025, na.rm = TRUE),
    CI_high = apply(res, 2, quantile, 0.975, na.rm = TRUE)
  )
  out
}