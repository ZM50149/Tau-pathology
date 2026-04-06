cf_tboost <- function(mydata){
  res <- data.frame()
  set.seed(123)
  B <- 2000
  beta_boot <- replicate(B, {
    idx <- sample(seq_len(nrow(mydata)), replace = TRUE)
    fit <- lm(y ~ x, data = mydata[idx, ])
    coef(fit)["x"]
  })
  t_res <- t.test(beta_boot, mu = 0)
  res[1,'yx'] <- paste0(sprintf("%.3f", t_res[["estimate"]]), "(", sprintf("%.3f", t_res[["conf.int"]][1]), ", ",sprintf("%.3f", t_res[["conf.int"]][2]),"); ",
                        ifelse(t_res[["p.value"]] < 0.001, "P < 0.001", paste0("P = ", sprintf("%.3f", t_res[["p.value"]]))))
  beta_boot <- replicate(B, {
    idx <- sample(seq_len(nrow(mydata)), replace = TRUE)
    fit <- lm(y ~ x+d, data = mydata[idx, ])
    coef(fit)["x"]
  })
  t_res <- t.test(beta_boot, mu = 0)
  res[1,'yxd'] <- paste0(sprintf("%.3f", t_res[["estimate"]]), "(", sprintf("%.3f", t_res[["conf.int"]][1]), ", ",sprintf("%.3f", t_res[["conf.int"]][2]),"); ",
                         ifelse(t_res[["p.value"]] < 0.001, "P < 0.001", paste0("P = ", sprintf("%.3f", t_res[["p.value"]]))))
  return(res)
}