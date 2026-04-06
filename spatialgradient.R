for (subj_tmp in subj) {
  y <- df_tau[grepl(subj_tmp, df_tau$Subject_File),][['Value']]
  y <- sort(y, decreasing = TRUE)
  x <- seq(0, 1, length.out = 200)
  fit <- lm(y ~ x)
  r_res <- cor.test(y, x, method = "pearson")
  res <- paste0(sprintf("%.3f (%.3f, %.3f); ", r_res[["estimate"]][["cor"]], r_res[["conf.int"]][1],  r_res[["conf.int"]][2]),
                ifelse(r_res[["p.value"]] < 0.001, "P < 0.001",sprintf("P = %.3f", r_res[["p.value"]])))
  df_r <- bind_rows(df_r, c(r= res))
  b[subj_tmp] <- coef(fit)['x'] 
}
