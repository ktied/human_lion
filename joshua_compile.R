#Tiedeman 2025

#https://smartgit.userecho.com/communities/1/topics/408-commit-option-to-selectdeselect-all-files-in-the-commit-dialog-table
#Super helpful: https://gis.stackexchange.com/questions/119993/convert-line-shapefile-to-raster-value-total-length-of-lines-within-cell
#https://www.rdocumentation.org/packages/rgeos/versions/0.5-3/topics/gLength
library(sp)
library(rgdal)
library(raster)
library(terra)
library(rgeos)
##Some shapefiles
boundary <- vect("data/Piketberg 2024 Habitat Mask Shapefil/Piketberg 2024 Habitat Mask Shapefile/PB_2024_mask_5sigma.shp")

vv <- rast(ext(boundary), res = boundary, vals = rep(1, 22000))



r_template <- rast(boundary, resolution = 500)
r <- rasterize(boundary, r_template, field = "sigma")
plot(r)
plot(boundary, add = T)

terraOptions(memfrac=.1)
#roads 

esa <- rast("data/GSME/esa_worldcover_IGGR_aoi15.tif") #I think this is really different 



#ESA 
lcc22 <- rast("//10.126.19.90/EAS_ind/ktiedeman/GSME/2022_Classification_28oct24_end2.tif")
c70 <- lcc22 == 5
c71 <- ifel(lcc22 == 5, 1, 0)


lc71 <- resample(c71, lcc, 'mean')
 
# c70
# #cover 2070
# c2070 <- lcc22ii == 20
# crop <- lcc22ii == 40

lcc2123 <- rast("data/GSME/Landcover/LCC-RF2021_2023ThresholdGrumetiPrediction_30m.tif")


#lcc22 <- project(esa, crs(lcc))

lcc2123 <- project(lcc2123, crs(lcc))
lcc22ii <- resample(lcc2123, lcc)

#####
#road <- vect("GSME/Roads/GSME_roads/GSME_roads.shp") #old 

road <- vect("data/GSME/GSME roads.gpkg")

roadrast <- terra::rasterize(road, lcc,field=1, touches=T, background=0)

#rivers 
riv <- vect("data/GSME/Rivers/Rivers/Rivers_SerengetiDB/Rivers/V5_Rivers_prj.shp")
crs(riv)

rivrast <- terra::rasterize(riv, lcc, fun = "count", field=1, touches=T, background = 0)
######

#####FUN STUFF #@@@@
#landcover
#trees
#c70 <- lcc == 4
#c70
#cover 2070
#c2070 <- lcc == 2
#crop <- lcc == 1

##Read the other rasters 
slope <- rast("data/GSME/Slope/Slope/GSE_slope30m.tif")
settledist <- rast("data/GSME/Settle_Dist.tif")


#Elephant - 5km (was really exactly 5.1 km from our data but I rounded it off).
################
## for now I would do Whoop - bub fun, really I should apply it to a list of the rasters, but I didn't so this next part is ugly
BubFun <- function(r, rad, reso){
  a <- aggregate(r, reso, mean)
  f <- focalWeight(a, rad, type=c('circle'))
  x <- focal(a, f)
  y <- disagg(x, reso)
  return(y)
}

#Can skip 
#crop5k <- BubFun(r=crop,rad=5000, reso=30)
#c20705k <- BubFun(r=c2070, rad=5000, reso=30)
#c705k <- BubFun(r=c70, rad=5000, reso=30)

#lcst5k <- c(crop5k, c705k, c20705k)
#names(lcst5k) <-  c("crop", "c70", "c2070")

#writeRaster(lcst5k, "EAS_ind/ktiedeman/GSME/LCC_5k_2016data_redo.tif")
####################
#ESA 
#lcc22 <- rast("EAS_ind/ktiedeman/GSME/2022_Classification_28oct24_end2.tif")
# c70 <- lcc22ii == 10
# c70
# #cover 2070
# c2070 <- lcc22ii == 20
# crop <- lcc22ii == 40

c70 <- lcc22ii == 4
c70
#cover 2070
c2070 <- lcc22ii == 2
crop <- lcc22ii == 1

crop5k <- BubFun(r=crop,rad=5000, reso=30)
c20705k <- BubFun(r=c2070, rad=5000, reso=30)
c705k <- BubFun(r=c70, rad=5000, reso=30)

lcst5k_22 <- c(crop5k, c705k, c20705k)
names(lcst5k_22) <-  c("crop", "c70", "c2070")

#writeRaster(lcst5k_22, "EAS_ind/ktiedeman/GSME/LCC_5k_2022data_esa.tif", overwrite=T)
writeRaster(lcst5k_22, "data/GSME/LCC_5k_2021_2023_oct.tif", overwrite=T)