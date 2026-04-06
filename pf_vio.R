pf_vio <- function(mydata,  y){
  mydata <- mydata %>% dplyr::mutate(Group = factor(Group))
  
  
  p <- ggplot(mydata,aes(x=Group,y=!!sym(y),fill=Group))+  # Var
    geom_violin(position = position_dodge(width = 0.9),
                trim = FALSE) +
    geom_boxplot(width = 0.2, position = position_dodge(width = 0.9)) +
    
    stat_summary(fun.y = mean, geom = "point", shape = 23, size=4, fill = "black")+
    scale_fill_manual(values= c("#1B7C73", "#5FB3A2", "#EFE6C8","#D6A04C","#9E2A2B"))+ 
    scale_color_manual(values=c("#008584","#74A892","#FAF2C3", "#E5C185","#C75129"))+
    scale_y_continuous(limits = c(0.8,2))+
    theme_bw()+ 
    theme(panel.grid=element_blank(),
          text=element_text(family="serif"),
          axis.text=element_text(color='black',size=20),
          axis.title=element_text(color='black',size=20), legend.position="none")
  p
}