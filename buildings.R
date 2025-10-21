library(sf)
library(osmdata)
library(dplyr)

boundary <- st_read("data/Piketberg 2024 Habitat Mask Shapefil/Piketberg 2024 Habitat Mask Shapefile/PB_2024_mask_5sigma.shp")


boundary <- st_transform(boundary, 4326)

# Simplify geometry (optional but helps)
boundary <- st_simplify(boundary, dTolerance = 0.001)
# 2. Get the polygon geometry
poly <- st_union(boundary)

# 3. Build Overpass query for buildings
q <- opq(bbox = st_bbox(poly)) %>%
  add_osm_feature(key = "building")

# 4. Get data
osm_buildings <- osmdata_sf(q)

# 5. Extract polygons (buildings)
buildings <- osm_buildings$osm_polygons

# 6. Clip exactly to your boundary (optional)
buildings_clipped <- st_intersection(buildings, poly)

# 7. Save to shapefile
st_write(buildings_clipped, "data/PB_2024_mask_5sigma_buildings.shp")

library(janitor)
buildings_clipped <- buildings_clipped %>%
  janitor::clean_names()  # converts addr:city → addr_city




buildings_clipped <- st_make_valid(buildings_clipped)
st_write(buildings_clipped, "data/PB_2024_mask_5sigma_buildings55.shp", append = FALSE)

#####################################################################

q2 <- opq(bbox = st_bbox(poly)) %>%
  add_osm_feature(key = "highway")

osm_roads <- tryCatch(
  osmdata_sf(q),
  error = function(e) {
    message("Overpass API failed: ", e$message)
    return(NULL)
  }
)

# ---- 3. Extract line geometries ----
if (!is.null(osm_roads)) {
  roads <- osm_roads$osm_lines
} else {
  roads <- NULL
}

# ---- 5. Clean field names ----
roads <- roads %>%
  janitor::clean_names() %>%
  st_make_valid()

# ---- 6. Clip exactly to boundary ----
cat("Clipping roads to shapefile boundary...\n")
roads_clipped <- st_intersection(roads, poly)

# ---- 7. Save as shapefile ----
if (!dir.exists("data")) dir.create("data")
out_path <- normalizePath("data/PB_2024_mask_5sigma_roads.shp", mustWork = FALSE)

# Remove old versions to avoid Windows path issues
old_files <- list.files("data", pattern = "PB_2024_mask_5sigma_roads.*", full.names = TRUE)
if (length(old_files) > 0) file.remove(old_files)

st_write(roads_clipped, out_path, append = FALSE)



