#Read ESA 
library(terra)

esa <- rast("data/ESA_landcoverpredictionv200_2021.tif")

#10	#006400	Tree cover
#20	#ffbb22	Shrubland
#30	#ffff4c	Grassland
#40	#f096ff	Cropland
#50	#fa0000	Built-up
#60	#b4b4b4	Bare / sparse vegetation

plot(esa)

ndvi <- rast("data/NDVI_Monthly_MODIS_2024_2025.tif")

ndvi24 <- ndvi[[1:12]]

ndvi25 <- ndvi[[13:nlyr(ndvi)]]

kraals <- read.csv("data/Kraals.csv")
# Convert WKT geometry column to SpatVector
v <- vect(kraals$Geometry, crs = "EPSG:4326")

# Add attributes back
v <- cbind(v, kraals[ , !names(kraals) %in% "geometry"])
# Set CRS if needed (e.g. WGS84)
crs(v) <- "EPSG:4326"

#Buffer around kraals 
Kbuff <- buffer(v, 500) #any buffer size, in meters 
plot(Kbuff)
#If you wanted a raster? 
v2 <- rasterize(v, ndvi25[[1]], fun="sum")
writeRaster(v2, "data/kraal_raster.tif")

water <- read.csv("data/Waters.csv")
vw <- vect(water$Geometry, crs = "EPSG:4326")
vw <- cbind(vw, water[ , !names(water) %in% "geometry"])

bore <- vw[vw$Type.of.Water == "Borehole",]
borerast <- rasterize(vw, ndvi25[[1]], fun = "sum")
writeRaster(borerast, "data/borehole_raster.tif")

otherwater <- vw[vw$Type.of.Water != "Borehole",]
otherwaterrast <- rasterize(otherwater, ndvi25[[1]], fun = "sum")
writeRaster(otherwaterrast, "data/non_borehold_raster.tif")

plot(esa)

plot(ndvi25[[1]])
plot(v, add = T)
plot(Kbuff, add = T)

waters <- vect("data/Africa waterbodies.shp")
pans <- vect("data/Figure 4_01 Namibia's surface waters and river catchments/Large (pans) seasonal standing water.shp")


plot(esa)
plot(waters, add = T)
plot(otherwater, add = T)
plot(v, add = T)
rivers <- vect("data/Figure 4_01 Namibia's surface waters and river catchments/Perennial_ephemeral_rivers.shp")


plot(esa)
plot(pans, add= T)
plot(rivers, add = T)
plot(v, add = T)

#####################

management <- vect("data/Updated Management Zones(1)/Updated Management Zones/Updated Management Zones.shp")
StudyArea <- vect("StudyArea_M.shp")
StudyArea <- project(StudyArea, crs(management))



cons <- vect("data/Atlas_ch_08_09/Figure 8_09 Conservation areas 2020/Protected_Areas_Atlas.shp")
y <- intersect(management, StudyArea)

z <- intersect(cons, StudyArea)

summary(y$zonation)

y2 <- y[y$AREANAME %in% c("Anabeb", "Omatendeka", "Sesfontein", "Ehi-Rovipuka")]
plot(y)
plot(y2, add = T, col = as.factor(y$zonation))
plot(StudyArea, add = T)


g <- rbind(y2, z)

g$zonation[g$NAME == "Etosha National Park"] <- "National Park"
plot(g, col= as.factor(g$zonation))

writeVector(g, "data/ManagementZones_StudyArea_park.shp")
