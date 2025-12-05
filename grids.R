#grid work
library(terra)
grid <- vect("Degree_albers.shp")
crs(grid) <- "+proj=aea +lat_1=-27 +lat_2=-27 +lat_0=-27 +lon_0=18.5 +ellps=bessel +units=m +no_defs"

e <- expanse(grid)


####


# Install terra if you don’t have it
# install.packages("terra")

library(terra)


# 2. Reproject to WGS84 (EPSG:4326)
shp_geo <- project(grid, "EPSG:4326")

# 3. Get bounding box and snap to 0.01° increments
ext <- ext(shp_geo)
step <- 0.01

xmin <- floor(ext[1] / step) * step
xmax <- ceiling(ext[2] / step) * step
ymin <- floor(ext[3] / step) * step
ymax <- ceiling(ext[4] / step) * step

# 4. Create an empty raster template with 0.01° resolution
r <- rast(ext(c(xmin, xmax, ymin, ymax)),
          resolution = step,
          crs = "EPSG:4326")
x <- r 
values(x) <- runif(ncell(x))


grid2 <- as.polygons(r)

writeVector(grid2, "data/degree_grid_kt.shp")



