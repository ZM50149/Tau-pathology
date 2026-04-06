bubble_f <- function(df){
  df_plot <- df %>%  mutate(Q  = -as.numeric(Q),
                            P  = -as.numeric(P),
                            Enrichment = as.numeric(Enrichment),
                            Enrichment = case_when(Enrichment >  6  ~  6, Enrichment < 2  ~ 2,TRUE ~  Enrichment),
                            Description =  factor(Description,levels = rev(Description)))
  
  p <- ggplot(df_plot,  aes(x = P, y = Description)) +
    geom_point(
      aes(size = Count, color = Enrichment),
      alpha = 0.9
    ) +
    scale_size_continuous(
      range = c(3, 10),
      name  = "GeneNumber"
    ) +
    scale_color_viridis_c(
      option = "C",
      name   = "Enrichment"
    ) +
    labs(
      x = "-log(Q)",
      y = NULL,
      title = "Top 20 of Pathway Enrichment"
    ) +
    scale_x_continuous(expand = c(0.1, 0.1))+
    theme_bw() +
    theme(
      text              = element_text(family = "Times", size = 12),
      panel.grid.major.y = element_blank(),
      panel.grid.minor   = element_blank(),
      panel.grid.major.x = element_line(linetype = "dashed", colour = "grey80")
    )
  p
}
