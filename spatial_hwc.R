#consolations


payment <- read.csv("data/HWC Payment database 3rd_24102025.xlsx - HWC Payment database 3rd_241020.csv")

payment$GPS.coordinates.East[payment$GPS.coordinates.East == 14] <- 1400


#payment$GPS.South <- payment$GPS.coordinates.South/100 * (-1)
#payment$GPS.East <- payment$GPS.coordinates.East/100 

pay <- payment


convert_ddmm <- function(value) {
  deg <- floor(value / 100)
  min <- value %% 100
  dec <- deg + min / 60
  return(dec)
}


pay$east_dd <- convert_ddmm(pay$GPS.coordinates.East)
pay$south_dd <- -convert_ddmm(pay$GPS.coordinates.South)

  
x <- vect(pay, geom=c( "east_dd", "south_dd"))
writeVector(x, "data/HWC_paymentLocations_update.shp", overwrite=T)
