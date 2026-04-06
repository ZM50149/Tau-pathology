
gweight_f <- function(X, Y){
  
  
  
  if (cor(t_orig, Y) < 0) {
    w_orig <- -w_orig
  }
  
  B <- 2000                       # bootstrap 次数
  p <- ncol(X)                    # 基因数
  
  W_boot <- matrix(NA_real_, nrow = p, ncol = B)
  
  for (b in seq_len(B)) {
    # 对脑区做有放回重抽样
    idx <- sample(seq_len(nrow(X)), size = nrow(X), replace = TRUE)
    
    fit_b <- plsr(Y[idx] ~ X[idx, ], ncomp = 1, validation = "none")
    
    # 当次的基因权重
    w_b <- as.vector(fit_b$loading.weights[, 1])
    
    # 统一符号：保证第一成分与当前 Y[idx] 的相关为正
    t_b <- scores(fit_b)[, 1]
    if (cor(t_b, Y[idx]) < 0) {
      w_b <- -w_b
    }
    
    W_boot[, b] <- w_b
  }
  
  se_w <- apply(W_boot, 1, sd, na.rm = TRUE)
  
  se_w[se_w == 0] <- NA
  
  z_gene <- w_orig / se_w
  
  # 双侧 p 值（正态近似）
  p_two_sided <- 2 * pnorm(-abs(z_gene))
  
  ## 4) 汇总结果表
  gene_result <- data.frame(
    gene        = colnames(X),
    weight      = w_orig,
    se          = se_w,
    z           = z_gene,
    p_two_sided = p_two_sided
  )
  
  gene_result <- gene_result %>% arrange(-abs(z))%>% mutate(p_adj = p.adjust(p_two_sided, method = "fdr"))
  return(gene_result)
}