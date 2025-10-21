library(terra)
r <- rast(system.file("ex/elev.tif", package="terra"))
r <- classify(r, cbind(-Inf, 400, NA))


y <- patches(r)
rz <- zonal(cellSize(y, unit="ha"), y, sum, as.raster=TRUE)
s <- ifel(rz < 100, NA, y)
plot(c(r,s))

plot(rz)
