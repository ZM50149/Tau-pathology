pf_scatt <- function(df_plot){
  net_cols <- c(A_VN  = "#BC3C29", B_SMN = "#0072B5", C_DAN = "#20854E", D_VAN = "#7876B1", E_LN  = "#E18727", F_FPN = "#F1B82D", G_DMN = "#8E6C8A")
  p <- ggplot(df_plot, aes(x = x, y = y, colour = labels, shape = labels)) +
    geom_point(size = 2.6, alpha = 0.85) +
    geom_smooth(data = df_plot,
                aes(x = x, y = y),
                method = "lm", se = FALSE, linewidth = 0.9,
                colour = "black",
                inherit.aes = FALSE) +
    scale_colour_manual(values = net_cols, name = "Network") +
    scale_shape_manual(values = c(16, 17, 15, 18, 9, 7,13), name = "Network") +
    labs(
      x = "X value",
      y = "Y value"
    ) +
    theme_classic(base_size = 12) +
    theme(
      legend.position = "right",
      text = element_text(family = "Times")
    )
  p
}