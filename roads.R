###roads


library(osmextract)
library(dplyr)
library(janitor)

# Load and prep your area
boundary <- st_read("data/Piketberg 2024 Habitat Mask Shapefil/Piketberg 2024 Habitat Mask Shapefile/PB_2024_mask_5sigma.shp") %>%
  st_transform(4326) %>%
  st_simplify(dTolerance = 0.001)

# Download from regional extract
oe_match(boundary)


roads <- oe_get(
  place = "South Africa",
  boundary = boundary,
  layer = "lines",     # OSM road geometries are in the 'lines' layer
  #match_by = "bbox",
  quiet = FALSE
)

# Keep only roads (highway=* tags)
roads <- roads %>%
  filter(!is.na(highway)) %>%
  janitor::clean_names() %>%
  st_make_valid()

# Clip to boundary
roads_clipped <- st_intersection(roads, st_union(boundary))

# Save to file

out_path <- normalizePath("data/PB_2024_mask_5sigma_roads.shp", mustWork = FALSE)


st_write(roads_clipped, out_path, append = FALSE)
