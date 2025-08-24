View(controlSpProfileAll)
str(controlSpProfileAll)
str(controlSpProfile)
controlSpProfileAll$study

if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager")

BiocManager::install("melt")
var_2<-controlSpProfileAll[controlSpProfileAll[,"study_name"]=="AG","Bacteroides_vulgatus"]
length(var_2)
detect<-length(which(var_2>0))/length(var_2)
data<-controlSpProfileAll[,setdiff(colnames(controlSpProfileAll),colnames(controlSpProfile))]
check_X<-length(which(apply(AllSpeciesDetectionPattern,1,function(x)(length(x[x>=0.05])))/ncol(AllSpeciesDetectionPattern)>=0.05))
check_X<-apply(AllSpeciesDetectionPattern,1,function(x)(length(x[x>=0.05])))/ncol(AllSpeciesDetectionPattern)
check_X<-length(which(check_X>=0.05))
which(check_X>=0.05)
check_X
temp_species <- names(which(apply(AllSpeciesDetectionPattern,1,function(x)(length(x[x>=0.05])))/ncol(AllSpeciesDetectionPattern)>=0.05))
colSums(AllSpeciesMeanAbundance[temp_species,])
length(which(colSums(AllSpeciesMeanAbundance[temp_species,])>0.90))/72
check_thres<-apply(AllSpeciesDetectionPattern[AllGutAssociatedSpecies,],2,function(x)(length(x[x>=0.05])))
