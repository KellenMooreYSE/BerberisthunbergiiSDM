# C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/RStudio/JBPlotsStats
# C:/Users/km2695
# C:/Users/johnn/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/RStudio/JBPlotsStats
# C:/Users/johnn

library(sf)
library(terra)

load("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/RStudio/Projects/JBPlotsStats")

#####
CT <- st_read("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Resources/Shapefiles/Connecticut Mainland/Connecticut_No_Water.shp")

CT <- st_transform(CT, "EPSG:6434")
CT_extent <- ext(CT)
CT_vect <- terra::vect(CT)
CT_extent <- terra::ext(CT_vect)

#####
Elevation <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/Elevation/Elevation.tif")

Elevation <- project(Elevation, "EPSG:6434")
Elevation <- crop(Elevation, CT_vect)
Elevation <- mask(Elevation, CT_vect)

#####
Local_Road_Proximity <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/CT Road Proximity/CT Roads 2026/Local_Road_Proximity.tif")

Local_Road_Proximity <- project(Local_Road_Proximity, "EPSG:6434")
Local_Road_Proximity <- resample(Local_Road_Proximity, Elevation)
Local_Road_Proximity <- crop(Local_Road_Proximity, CT_vect)
Local_Road_Proximity <- mask(Local_Road_Proximity, CT_vect)

crs(Local_Road_Proximity) == crs(Elevation)
ext(Local_Road_Proximity) == ext(Elevation)
res(Local_Road_Proximity)  == res(Elevation)

#####
Trail_Proximity <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/CT Road Proximity/CT Roads 2026/Trail_Proximity.tif")

Trail_Proximity <- project(Trail_Proximity, "EPSG:6434")
Trail_Proximity <- resample(Trail_Proximity, Elevation)
Trail_Proximity <- crop(Trail_Proximity, CT_vect)
Trail_Proximity <- mask(Trail_Proximity, CT_vect)

crs(Trail_Proximity) == crs(Elevation)
ext(Trail_Proximity) == ext(Elevation)
res(Trail_Proximity)  == res(Elevation)

#####
Soil_Farm_Class <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/CT Soils Farm Class/CT_Soils_Farm_Class.tif")

Soil_Farm_Class <- project(Soil_Farm_Class, "EPSG:6434")
Soil_Farm_Class <- resample(Soil_Farm_Class, Elevation)
Soil_Farm_Class <- crop(Soil_Farm_Class, CT_vect)
Soil_Farm_Class <- mask(Soil_Farm_Class, CT_vect)

crs(Soil_Farm_Class) == crs(Elevation)
ext(Soil_Farm_Class) == ext(Elevation)
res(Soil_Farm_Class)  == res(Elevation)

#####
NDVI <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/NDVI/Mosaicked Raster/NDVI.tif")

NDVI <- project(NDVI, "EPSG:6434")
NDVI <- resample(NDVI, Elevation)
NDVI <- crop(NDVI, CT_vect)
NDVI <- mask(NDVI, CT_vect)

#####
Water_Proximity <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/CT Water Proxmity/CT_Water_Proximity_Continous.tif")

Water_Proximity <- project(Water_Proximity, "EPSG:6434")
Water_Proximity <- resample(Water_Proximity, Elevation)
Water_Proximity <- crop(Water_Proximity, CT_vect)
Water_Proximity <- mask(Water_Proximity, CT_vect)

#####
Land_Use_History <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/1934 Connecticut/CT_1934.tif")

Land_Use_History <- project(Land_Use_History, "EPSG:6434")
Land_Use_History <- resample(Land_Use_History, Elevation)
Land_Use_History <- crop(Land_Use_History, CT_vect)
Land_Use_History <- mask(Land_Use_History, CT_vect)

#####
Land_Cover <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/CT Land Cover/land_cover")

Land_Cover <- project(Land_Cover, "EPSG:6434")
Land_Cover <- resample(Land_Cover, Elevation)
Land_Cover <- crop(Land_Cover, CT_vect)
Land_Cover <- mask(Land_Cover, CT_vect)

#####
Elevation5 <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/Elevation/Elevation5.tif")

Elevation5 <- project(Elevation5, "EPSG:6434")
Elevation5 <- resample(Elevation5, Elevation)
Elevation5 <- crop(Elevation5, CT_vect)
Elevation5 <- mask(Elevation5, CT_vect)

#####
Soil_Drainage_Class <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/Soil Drainage/NumSoilDrain.tif")

Soil_Drainage_Class <- project(Soil_Drainage_Class, "EPSG:6434")
Soil_Drainage_Class <- resample(Soil_Drainage_Class, Elevation)
Soil_Drainage_Class <- crop(Soil_Drainage_Class, CT_vect)
Soil_Drainage_Class <- mask(Soil_Drainage_Class, CT_vect)

Soil_Drainage_Class

#####
Sand <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/Soil Catena/SandContent.tif")

Sand <- project(Sand, "EPSG:6434")
Sand <- resample(Sand, Elevation)
Sand <- crop(Sand, CT_vect)
Sand <- mask(Sand, CT_vect)

#####
Organic_Matter <- terra::rast("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/New Ecological Conditions GIS Data/Soil Catena/Soil_OM.tif")

Organic_Matter <- project(Organic_Matter, "EPSG:6434")
Organic_Matter <- resample(Organic_Matter, Elevation)
Organic_Matter <- crop(Organic_Matter, CT_vect)
Organic_Matter <- mask(Organic_Matter, CT_vect)

Organic_Matter

#####
rm(CT, CT_extent, CT_vect, Elevation)

detach("package:sf", unload = TRUE)
detach("package:terra", unload = TRUE)

#####
git pull origin main
git push origin main
git add .



git add ""
git rm ""
git commit -m "Resolve merge conflicts"
git push origin main
