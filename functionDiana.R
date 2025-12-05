#Diana Function in Terra 

library(terra)

# Define a function to process the raster for a given year
process_raster <- function(rs, thresh, clump) {

    # Extract the specific band you're interested in
  rs2 <- rs$Percent_Tree_Cover
  
  # Apply sieve operation 
  rs3 <- ifel(rs2 >= thresh, 1, 0) # Everything  50 and above becomes 1
  x <- sieve(rs3, clump) #3+ pixels of same value kept  
  
  # Get logical raster where values are 1
  logical_rast <- x == 1
  
  # Find the indices of pixels with the specified value
  indices <- which(values(logical_rast))
  
  # Extract latitude values using the indices
  coords <- xyFromCell(x, indices)
  
  # Extract latitude component from the coordinates
  latitudes <- coords[, 2]
  
  # Get the maximum latitude
  max_latitude <- max(latitudes)
  
  return(max_latitude)
}

# Define the file paths for each year
file_paths <- list("data/other/Percent_Tree_cover_2000.tif",
                   "data/other/Percent_Tree_cover_2005_2.tif",
                   "data/other/Percent_Tree_cover_2010.tif",
                   "data/other/Percent_Tree_cover_2015.tif",
                   
                   "data/other/Percent_Tree_cover_2020.tif")#,
                  # "data/other/Percent_Tree_cover_2008_2.tif")

# Process each raster and print the maximum latitude
for (file_path in file_paths) {
  rs <- rast(file_path)
  max_latitude <- process_raster(rs, thresh = 50, clump = 20)
  print(paste("Year:", substr(file_path, 31, 34), "Max Latitude:", max_latitude))
}
