library(terra)
setwd("C:/Users/Hyaena/Documents/human_lion")
filename <- system.file("ex/elev.tif", package="terra")
r <- rast(filename)

set.seed(7222021)
points <- spatSample(r, 5, as.points=TRUE)
crds(points)


extract(r, points, xy=TRUE)


rs <- rast("data/other/Percent_Tree_cover_2005_2.tif") #Why would the max be 50. why 
rs <- rast("data/other/Percent_Tree_cover_2005_2.tif")


plot(rs)

rs2 <- rs$Percent_Tree_Cover

#https://stackoverflow.com/questions/35580730/raster-of-latitudes-and-longitudes
value_of_interest <- 50  # Change this to your desired value

logical_rast <- rs2 >= value_of_interest

# Find the indices of pixels with the specified value
indices <- which(values(logical_rast))#, cells = TRUE)
# Extract latitude values using the indices
coords <- xyFromCell(rs2, indices)

# Extract latitude component from the coordinates
latitudes <- coords[, 2]

# Get the maximum latitude
max_latitude <- max(latitudes)

# Print the maximum latitude
print(max_latitude)



#Sieve attempt 
rs3 <- ifel(rs2$Percent_Tree_Cover > 50, 1,0)
x <- sieve(rs3, 3)

plot(x)
plot(rs3)



#############################


rs <- rast("data/other/Percent_Tree_cover_2005_2.tif") #
plot(rs)

rs2 <- rs$Percent_Tree_Cover

#Sieve attempt 
rs3 <- ifel(rs2$Percent_Tree_Cover > 50, 1,0) #everything above 50 becomes 1 
x <- sieve(rs3, 3)

plot(x)
plot(rs3)

#https://stackoverflow.com/questions/35580730/raster-of-latitudes-and-longitudes
value_of_interest <- 1  # Change this to your desired value

logical_rast <- rs3 == value_of_interest

# Find the indices of pixels with the specified value
indices <- which(values(logical_rast))#, cells = TRUE)
# Extract latitude values using the indices
coords <- xyFromCell(rs3, indices)

# Extract latitude component from the coordinates
latitudes <- coords[, 2]

# Get the maximum latitude
max_latitude <- max(latitudes)

# Print the maximum latitude
print(max_latitude)




# 
# r <- rast(nrows=18, ncols=18, xmin=0, vals=0, crs="local")
# r[2, 5] <- 1
# r[5:8, 2:3] <- 2
# r[7:12, 10:15] <- 3
# r[15:16, 15:18] <- 4
# freq(r, bylayer=FALSE)
# 
# x <- sieve(r, 8)
# y <- sieve(r, 9)
