# BioMod Species Distribution Model Walk Through (K. Moore)
<<<<<<< HEAD
=======

This file is the walk through for how we created the species distribution model(s) for our research, titled "Proposed Species Distribution Modeling of Japanese Barberry for Connecticut's Forests."

Our research utilizes the "biomod2" package, created by Wilfried Thuiller, Damien Georges and Robin Engler in 2012. "Biomod2" allows us to recreate the ensemble species distribution model that the U.S. Geological Survey created (using Software Assisted Habitat Modeling) within RStudio. Through recent updates, ["biomod2" is now able to create models for binary, ordinal, and continous data](https://cran.r-project.org/web/packages/biomod2/index.html).

This walk through will review creating a model using binary presence/absence data. The raw code for the [presence/absence](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/OccurrenceSDM.rmd), [categorical](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/CategoricalSDM.rmd), and [abundance](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/AbundanceSDM.rmd) models can be found within this repository.

## Packages

The following packages are required to run this code:

```
install.packages("biomod2", dependencies = TRUE)
install.packages("dplyr")
install.packages("ggplot2")
install.packages("sf")

library(dplyr)
library(sf)
library(biomod2)
library(ggplot2)

```

Additionally, I will use my own uploaded data for the response variable, coordinates, and explanatory variables.

## Explanatory Variables and Coordinates

First, I created a raster with multiple layers, each layer representing an individual raster for each of the eleven explanatory variables for the model. Make sure all rasters has the same coordinate system, resolution, and extent.

```
JB.expl_raster <- c(Land_Use_History,
                    Local_Road_Proximity,
                    Trail_Proximity,
                    Soil_Farm_Class,
                    Water_Proximity,
                    Elevation5,
                    Land_Cover,
                    NDVI,
                    Sand,
                    Organic_Matter,
                    Soil_Drainage_Class)
```

The following code is how I created two data tables: one with the response variable and another with just the coordinates.

First, I selected the latitude, longitude, and response variable (occurrence) from my uploaded data.

```
JB_Entry_Data <- JBPlotsStats %>% dplyr::select("Latitude",
                                                "Longitude",
                                                "Occurrence")
                                                
JB_Biomod_Data.Sorted <- JB_Entry_Data
```

Afterward, I turn the coordinate columns into a shapefile using the st_as_sf() function and transformed it to the same coordinate system as my rasters (NAD83(2011) / Connecticut (feet)). The repojected coordinates were then added to a brand new data frame with just those two columns. Make sure that the coordinates are in the same order as your response variable so that the model acurrately maps and make predictions based off the the two data frames.

```
JB_Points.sf <- st_as_sf(JB_Biomod_Data.Sorted,
                         coords = c('Longitude', 'Latitude'),
                         crs    = 4326)  

JB_Points.Reprojected <- st_transform(JB_Points.sf, 
                                      crs = "EPSG:6434")

JB_Biomod_Data.Sorted[, 1:2] <- as.data.frame(st_coordinates(JB_Points.Reprojected))

JB_Coordinates <- JB_Biomod_Data.Sorted[, 1:2]

head(JB_Coordinates)
head(JB_Biomod_Data.Sorted[, 1:2])

rm(JB_Points.Reprojected, JB_Points.sf, avg_row1, avg_row2, JB_Entry_Data)
```

##Occurrence BioMod Data Formatting

Now that the response variable, coordinates, and explantory variables are prepared, we can formate the data into a useable object for the model.

More information on the different options for formatting input data can be found [here](https://biomodhub.github.io/biomod2/reference/BIOMOD_FormatingData.html).

```
JB_Biomod_Eval_Data.O <- BIOMOD_FormatingData(resp.name = "Berberis thunbergii",
                                              resp.var = JB_Biomod_Data.Sorted$Occurrence,
                                              resp.xy = JB_Coordinates,
                                              expl.var = JB.expl_raster,
                                              eval.resp.var = JB_Biomod_Data.Sorted$Occurrence,
                                              eval.resp.xy = JB_Coordinates,
                                              eval.expl.var = JB.expl_raster,
                                              data.type = 'binary')
```

The important parts of this code is the "resp.var," which we inputed the column with our response data, "resp.xy," with our coordinate data frame, and "expl.var," with the raster containing our 11 explanatory variables.

The following lines starting with "eval" mean it will use that input data to test the model independently. Later in this project, we'll evaluate our data by splitting our current input data into different combinations of calibration and validation data, so the input and evaluation data are all the same.

Finally, enter "data.type = binary" since this is binary presence/absence data.

```
print(JB_Biomod_Eval_Data.O)
summary(JB_Biomod_Eval_Data.O)
plot(JB_Biomod_Eval_Data.O)
```

The print function will show a summary of all inputs into the model, include species name (determined by "resp.var"), the number of presences, absences, and undefined points, and a summary of each explantory variable. The summary function will summarize the input response variable, and plotting the formatted data will map where each of the input variables are located based on the entered coordinates.

## Cross Validation

To learn more about creating a cross validation table with "biomod," refer to this [website](https://biomodhub.github.io/biomod2/reference/bm_CrossValidation.html).

Since this project uses the same data for both calibration and validation, we used cross validation to create different combinations of the input data to be used as calibration and validation.

```
set.seed(392)
JB_Occ_Biomod_CrossValidation.b <- bm_CrossValidation(bm.format = JB_Biomod_Eval_Data.O,
                                                       strategy = 'block',
                                                       k = 4,
                                                       nb.rep = 1,
                                                       do.full.models = TRUE)
```

Using 'strategy = 'block'", we stratified the input data into randomly selected blocks. Using block randomly shuffles and adds the input data rows into each block, while k-fold takes into account the geographic location of each response variable before systematically added them into blocks.

"k" is the number of different "runs" for the cross validation, or how many combinations of blocks it will make. Each run will have a random selection of rows selected to train (calibrate) the model inside the block, and all the rows not included in the block will be used to test (validate) the model. "nb. rep" determines the number replications of each block, and "do.full.models = TRUE" means that it will include a run in which all the data is used for validation (and therefor none will be used for validation).

Keep in mind that for each run, replication, and later each model chosen, that will be an individual submodel assessed through biomod, which will add extra data/objects to all future processes. Currently, this walk through will have 25 submodels (five runs, including the all-data run, and five models).

```
print(JB_Occ_Biomod_CrossValidation.b)

plot(JB_Biomod_Eval_Data.O, calib.lines = JB_Occ_Biomod_CrossValidation.b)
```

We can print the cross validation to see which rows were included in each block, or plot the cross validation to see where the rows for each block are located.

```
JB_CV_Splits.b <- JB_Occ_Biomod_CrossValidation.b
saveRDS(JB_CV_Splits.b, 'JB_CV_Splits_b.rds')
```

For ease of use, you can save the cross validation as an RDS file. Note that the cross validation was created using the formatted data for the occurrence biomod, so it will only work with said formatted data and it not transferrable to other models.

## User Defined Model Options

To learn more about customizing the models within biomod, go to this [website](https://biomodhub.github.io/biomod2/reference/bm_ModelingOptions.html).

"Biomod2" allows users to customize the background models used for the ensemble model. There are two ways to accomplish this.

First, make a data frame with the models you want to use as the columns. This research uses Generalized Liner Models (GLM), RandomForest (RF), Gradient Boosted Regression (GBM), Multivariate Adaptive Regression Splines (MARS), and Generalized Additive Models (GAM).

```
JB_Occ_Models <- c('GLM', 'RF', 'GBM', 'MARS', 'GAM')
```

Then, using the list() function, you can change the paramters of the above chosen models. Here is what that looks like for the MARS model, where I decreased the threshold from the default value.

```
user.MARS <-  list('for_all_datasets' = list(degree = 3, 
                                             nk = 50,  
                                             penalty = 1, 
                                             thresh = 0.0001))
```

Apend that into its own list by using the following code. To find the name of the models to use in the list, use the user.opt@options function, which will also show you the current paramenters of each model.

```
user.opt@options

user.val <- list(MARS.binary.earth.earth = user.MARS)

user.opt <- bm_ModelingOptions(data.type = 'binary',
                            models = JB_Occ_Models,
                            strategy = 'user.defined',
                            user.base = 'default',
                            user.val = user.val,
                            bm.format = JB_Biomod_Eval_Data.O)
```

Speaking of parameters, you can view and edit the paramters of the model directly by typing out the source/address and setting it equal to number. Below, I set the number of trees in the RF and GBM models to 500 by calling them out directly.

```
user.opt@options[["RF.binary.randomForest.randomForest"]]@args.values[['_allData_allRun']]$ntree = 500
user.opt@options[['GBM.binary.gbm.gbm']]@args.values[['_allData_allRun']]$n.trees = 500
```

## Model Creation

Now that our data is formatted, the cross validation table has been created, and our parameters and options are customized, we can create the biomod model. For more information on how to create and customize the biomod model, visit this [website](https://biomodhub.github.io/biomod2/reference/BIOMOD_Modeling.html).

First, make sure you have a data frame called Model ID. This is where the names for the individual models will be held.

```
Model_Id <- c('Model.id')
```

Next, the follow code, using the BIOMOD_Modeling() function creates the full model. Out formatted data, modeling ID, model, cross validation table, and parameter options are added below as such.

```
JB_Occurrence_Biomod_Model <- BIOMOD_Modeling(bm.format = JB_Biomod_Eval_Data.O,
                                             modeling.id = Model_Id,
                                             models = c('GLM', 'RF', 'GBM', 'MARS', 'GAM'),
                                             CV.strategy = 'user.defined',
                                             CV.user.table = JB_CV_Splits.b,
                                             OPT.strategy = 'user.defined',
                                             OPT.user = user.opt,
                                             metric.eval = c('KAPPA',
                                                             'ACCURACY',
                                                             'BIAS'),
                                             var.import = 10,
                                             seed.val = 392)
```

Since we defined our own cross validation table and model options, "CV.strategy" and "OPT.strategy" are both user defined, and our objects containing our defined options are added just after those lines.

"metric.eval" will create evalutions based on the selected metrics. These metrics can be visualized or added to a data frame later.

"var.import" determines the number of permutations used to assess variable importance, which will be described later.

Similarly to the data formatting, you can print the model to view the directory, species name, explanatory variables, the computed models, and the failed models. The failed models are particularly important as it gives a clue on if a model or run is not suitable for the overal model.

```
print(JB_Occurrence_Biomod_Model)
```

## Internal Model Data

Once the overall model is created, there are several ways to look at the internal data.

get_formal_data() will return the same result as the print() function for the aformentioned biomod formatting.
get_calib_lines() shows the calibration/validation splits and runs, the same result as print() for the cross validation table
get_options() shows the parameters of the input models, similar to using user.opt@options like above

```
get_formal_data(JB_Occurrence_Biomod_Model)
get_calib_lines(JB_Occurrence_Biomod_Model)
get_options(JB_Occurrence_Biomod_Model)
```

We can also see the names of each of the individual models. Since we selected 4+1 runs and 5 input models, we will have 25 unqiue models, all corresponding to a run and a input model. We can see the names by using the get_built_models() function.

```
get_built_models(JB_Occurrence_Biomod_Model)
```

We can also call out models with spcific charactersitics.

Using "full.name" we can call out a singular model.

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = 'Berberis.thunbergii_allData_RUN1_RF', PA = NULL, run = NULL, algo = NULL)

# Result: [1] "Berberis.thunbergii_allData_RUN1_RF"
```

We didn't use psuedo-absence data for this walk through, but if we did, we can call it out by specifying "PA".

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = 'allData', run = NULL, algo = NULL)
```

Using "run" we can call out all models that computed a certain run (or combination of calibration and validation rows).
```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = NULL, algo = 'RF', run = NULL)

# Result: [1] "Berberis.thunbergii_allData_RUN1_RF"   "Berberis.thunbergii_allData_RUN2_RF"   "Berberis.thunbergii_allData_RUN3_RF"  
[4] "Berberis.thunbergii_allData_RUN4_RF"   "Berberis.thunbergii_allData_allRun_RF"
```

And finally, we can call out specific input models using "algo"

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = NULL, algo = NULL, run = 'RUN3')

# Result: [1] "Berberis.thunbergii_allData_RUN3_GLM"  "Berberis.thunbergii_allData_RUN3_RF"   "Berberis.thunbergii_allData_RUN3_GBM" 
[4] "Berberis.thunbergii_allData_RUN3_MARS" "Berberis.thunbergii_allData_RUN3_GAM" 
```

## Model Output Data

Here's how to find all the tabular output data.

### Predictions

Use get_predictions() to see the predictions for each built model. Adding "model.as.col = TRUE" makes each built model its own column instead of a row, which is helpful to compare predictions between the built models.

When converting the predictions into a data frame, I binded the columns contaning the coordinates and response variables to that the location of the predictions are evident.

```
get_predictions(JB_Occurrence_Biomod_Model)
get_predictions(JB_Occurrence_Biomod_Model, model.as.col = TRUE)

Occurrence_BioMod_Predictions <- as.data.frame(get_predictions(JB_Occurrence_Biomod_Model, model.as.col = TRUE))
Occurrence_BioMod_Predictions <- cbind(JB_Biomod_Data.Sorted, Occurrence_BioMod_Predictions)
View(Occurrence_BioMod_Predictions)
```
### Evaluations

get_evaluations() shows the values for the aforementioned evaluation matrics (BIAS, ACCURACY, KAPPA). The data frame not only shows the evaluation metrics for each built model, but it also creates columns for the data type, run, and algo, so you can compare evaluations across each of them.

```
get_evaluations(JB_Occurrence_Biomod_Model)

Occurrence_BioMod_Evaluations <- as.data.frame(get_evaluations(JB_Occurrence_Biomod_Model))
View(Occurrence_BioMod_Evaluations)
```

### Variable Importance

Finally, get_variables_importance() shows the variable importance for each of the explanatory variables, once again across the built models, data types, runs, and algos.

```
get_variables_importance(JB_Occurrence_Biomod_Model)

Occurrence_BioMod_VarImportance <- as.data.frame(get_variables_importance(JB_Occurrence_Biomod_Model))
View(Occurrence_BioMod_VarImportance)
```
>>>>>>> 022399381ce089d25db384542300b11c4e9e4680

This file is the walk through for how we created the species distribution model(s) for our research, titled "Proposed Species Distribution Modeling of Japanese Barberry for Connecticut's Forests."

Our research utilizes the "biomod2" package, created by Wilfried Thuiller, Damien Georges and Robin Engler in 2012. "Biomod2" allows us to recreate the ensemble species distribution model that the U.S. Geological Survey created (using Software Assisted Habitat Modeling) within RStudio. Through recent updates, ["biomod2" is now able to create models for binary, ordinal, and continous data](https://cran.r-project.org/web/packages/biomod2/index.html).

This walk through will review creating a model using binary presence/absence data. The raw code for the [presence/absence](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/OccurrenceSDM.rmd), [categorical](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/CategoricalSDM.rmd), and [abundance](https://github.com/KellenMooreYSE/BerberisthunbergiiSDM/blob/main/AbundanceSDM.rmd) models can be found within this repository.

## Packages

The following packages are required to run this code:

```
install.packages("biomod2", dependencies = TRUE)
install.packages("dplyr")
install.packages("ggplot2")
install.packages("sf")

library(dplyr)
library(sf)
library(biomod2)
library(ggplot2)

```

Additionally, I will use my own uploaded data for the response variable, coordinates, and explanatory variables.

## Explanatory Variables and Coordinates

First, I created a raster with multiple layers, each layer representing an individual raster for each of the eleven explanatory variables for the model. Make sure all rasters has the same coordinate system, resolution, and extent.

```
JB.expl_raster <- c(Land_Use_History,
                    Local_Road_Proximity,
                    Trail_Proximity,
                    Soil_Farm_Class,
                    Water_Proximity,
                    Elevation5,
                    Land_Cover,
                    NDVI,
                    Sand,
                    Organic_Matter,
                    Soil_Drainage_Class)
```

The following code is how I created two data tables: one with the response variable and another with just the coordinates.

First, I selected the latitude, longitude, and response variable (occurrence) from my uploaded data.

```
JB_Entry_Data <- JBPlotsStats %>% dplyr::select("Latitude",
                                                "Longitude",
                                                "Occurrence")
                                                
JB_Biomod_Data.Sorted <- JB_Entry_Data
```

Afterward, I turn the coordinate columns into a shapefile using the st_as_sf() function and transformed it to the same coordinate system as my rasters (NAD83(2011) / Connecticut (feet)). The repojected coordinates were then added to a brand new data frame with just those two columns. Make sure that the coordinates are in the same order as your response variable so that the model acurrately maps and make predictions based off the the two data frames.

```
JB_Points.sf <- st_as_sf(JB_Biomod_Data.Sorted,
                         coords = c('Longitude', 'Latitude'),
                         crs    = 4326)  

JB_Points.Reprojected <- st_transform(JB_Points.sf, 
                                      crs = "EPSG:6434")

JB_Biomod_Data.Sorted[, 1:2] <- as.data.frame(st_coordinates(JB_Points.Reprojected))

JB_Coordinates <- JB_Biomod_Data.Sorted[, 1:2]

head(JB_Coordinates)
head(JB_Biomod_Data.Sorted[, 1:2])

rm(JB_Points.Reprojected, JB_Points.sf, avg_row1, avg_row2, JB_Entry_Data)
```

##Occurrence BioMod Data Formatting

Now that the response variable, coordinates, and explantory variables are prepared, we can formate the data into a useable object for the model.

More information on the different options for formatting input data can be found [here](https://biomodhub.github.io/biomod2/reference/BIOMOD_FormatingData.html).

```
JB_Biomod_Eval_Data.O <- BIOMOD_FormatingData(resp.name = "Berberis thunbergii",
                                              resp.var = JB_Biomod_Data.Sorted$Occurrence,
                                              resp.xy = JB_Coordinates,
                                              expl.var = JB.expl_raster,
                                              eval.resp.var = JB_Biomod_Data.Sorted$Occurrence,
                                              eval.resp.xy = JB_Coordinates,
                                              eval.expl.var = JB.expl_raster,
                                              data.type = 'binary')
```

The important parts of this code is the "resp.var," which we inputed the column with our response data, "resp.xy," with our coordinate data frame, and "expl.var," with the raster containing our 11 explanatory variables.

The following lines starting with "eval" mean it will use that input data to test the model independently. Later in this project, we'll evaluate our data by splitting our current input data into different combinations of calibration and validation data, so the input and evaluation data are all the same.

Finally, enter "data.type = binary" since this is binary presence/absence data.

```
print(JB_Biomod_Eval_Data.O)
summary(JB_Biomod_Eval_Data.O)
plot(JB_Biomod_Eval_Data.O)
```

The print function will show a summary of all inputs into the model, include species name (determined by "resp.var"), the number of presences, absences, and undefined points, and a summary of each explantory variable. The summary function will summarize the input response variable, and plotting the formatted data will map where each of the input variables are located based on the entered coordinates.

## Cross Validation

To learn more about creating a cross validation table with "biomod," refer to this [website](https://biomodhub.github.io/biomod2/reference/bm_CrossValidation.html).

Since this project uses the same data for both calibration and validation, we used cross validation to create different combinations of the input data to be used as calibration and validation.

```
set.seed(392)
JB_Occ_Biomod_CrossValidation.b <- bm_CrossValidation(bm.format = JB_Biomod_Eval_Data.O,
                                                       strategy = 'block',
                                                       k = 4,
                                                       nb.rep = 1,
                                                       do.full.models = TRUE)
```

Using 'strategy = 'block'", we stratified the input data into randomly selected blocks. Using block randomly shuffles and adds the input data rows into each block, while k-fold takes into account the geographic location of each response variable before systematically added them into blocks.

"k" is the number of different "runs" for the cross validation, or how many combinations of blocks it will make. Each run will have a random selection of rows selected to train (calibrate) the model inside the block, and all the rows not included in the block will be used to test (validate) the model. "nb. rep" determines the number replications of each block, and "do.full.models = TRUE" means that it will include a run in which all the data is used for validation (and therefor none will be used for validation).

Keep in mind that for each run, replication, and later each model chosen, that will be an individual submodel assessed through biomod, which will add extra data/objects to all future processes. Currently, this walk through will have 25 submodels (five runs, including the all-data run, and five models).

```
print(JB_Occ_Biomod_CrossValidation.b)

plot(JB_Biomod_Eval_Data.O, calib.lines = JB_Occ_Biomod_CrossValidation.b)
```

We can print the cross validation to see which rows were included in each block, or plot the cross validation to see where the rows for each block are located.

```
JB_CV_Splits.b <- JB_Occ_Biomod_CrossValidation.b
saveRDS(JB_CV_Splits.b, 'JB_CV_Splits_b.rds')
```

For ease of use, you can save the cross validation as an RDS file. Note that the cross validation was created using the formatted data for the occurrence biomod, so it will only work with said formatted data and it not transferrable to other models.

## User Defined Model Options

To learn more about customizing the models within biomod, go to this [website](https://biomodhub.github.io/biomod2/reference/bm_ModelingOptions.html).

"Biomod2" allows users to customize the background models used for the ensemble model. There are two ways to accomplish this.

First, make a data frame with the models you want to use as the columns. This research uses Generalized Liner Models (GLM), RandomForest (RF), Gradient Boosted Regression (GBM), Multivariate Adaptive Regression Splines (MARS), and Generalized Additive Models (GAM).

```
JB_Occ_Models <- c('GLM', 'RF', 'GBM', 'MARS', 'GAM')
```

Then, using the list() function, you can change the paramters of the above chosen models. Here is what that looks like for the MARS model, where I decreased the threshold from the default value.

```
user.MARS <-  list('for_all_datasets' = list(degree = 3, 
                                             nk = 50,  
                                             penalty = 1, 
                                             thresh = 0.0001))
```

Apend that into its own list by using the following code. To find the name of the models to use in the list, use the user.opt@options function, which will also show you the current paramenters of each model.

```
user.opt@options

user.val <- list(MARS.binary.earth.earth = user.MARS)

user.opt <- bm_ModelingOptions(data.type = 'binary',
                            models = JB_Occ_Models,
                            strategy = 'user.defined',
                            user.base = 'default',
                            user.val = user.val,
                            bm.format = JB_Biomod_Eval_Data.O)
```

Speaking of parameters, you can view and edit the paramters of the model directly by typing out the source/address and setting it equal to number. Below, I set the number of trees in the RF and GBM models to 500 by calling them out directly.

```
user.opt@options[["RF.binary.randomForest.randomForest"]]@args.values[['_allData_allRun']]$ntree = 500
user.opt@options[['GBM.binary.gbm.gbm']]@args.values[['_allData_allRun']]$n.trees = 500
```

## Model Creation

Now that our data is formatted, the cross validation table has been created, and our parameters and options are customized, we can create the biomod model. For more information on how to create and customize the biomod model, visit this [website](https://biomodhub.github.io/biomod2/reference/BIOMOD_Modeling.html).

First, make sure you have a data frame called Model ID. This is where the names for the individual models will be held.

```
Model_Id <- c('Model.id')
```

Next, the follow code, using the BIOMOD_Modeling() function creates the full model. Out formatted data, modeling ID, model, cross validation table, and parameter options are added below as such.

```
JB_Occurrence_Biomod_Model <- BIOMOD_Modeling(bm.format = JB_Biomod_Eval_Data.O,
                                             modeling.id = Model_Id,
                                             models = c('GLM', 'RF', 'GBM', 'MARS', 'GAM'),
                                             CV.strategy = 'user.defined',
                                             CV.user.table = JB_CV_Splits.b,
                                             OPT.strategy = 'user.defined',
                                             OPT.user = user.opt,
                                             metric.eval = c('KAPPA',
                                                             'ACCURACY',
                                                             'BIAS'),
                                             var.import = 10,
                                             seed.val = 392)
```

Since we defined our own cross validation table and model options, "CV.strategy" and "OPT.strategy" are both user defined, and our objects containing our defined options are added just after those lines.

"metric.eval" will create evalutions based on the selected metrics. These metrics can be visualized or added to a data frame later.

"var.import" determines the number of permutations used to assess variable importance, which will be described later.

Similarly to the data formatting, you can print the model to view the directory, species name, explanatory variables, the computed models, and the failed models. The failed models are particularly important as it gives a clue on if a model or run is not suitable for the overal model.

```
print(JB_Occurrence_Biomod_Model)
```

## Internal Model Data

Once the overall model is created, there are several ways to look at the internal data.

get_formal_data() will return the same result as the print() function for the aformentioned biomod formatting.
get_calib_lines() shows the calibration/validation splits and runs, the same result as print() for the cross validation table
get_options() shows the parameters of the input models, similar to using user.opt@options like above

```
get_formal_data(JB_Occurrence_Biomod_Model)
get_calib_lines(JB_Occurrence_Biomod_Model)
get_options(JB_Occurrence_Biomod_Model)
```

We can also see the names of each of the individual models. Since we selected 4+1 runs and 5 input models, we will have 25 unqiue models, all corresponding to a run and a input model. We can see the names by using the get_built_models() function.

```
get_built_models(JB_Occurrence_Biomod_Model)
```

We can also call out models with spcific charactersitics.

Using "full.name" we can call out a singular model.

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = 'Berberis.thunbergii_allData_RUN1_RF', PA = NULL, run = NULL, algo = NULL)

# Result: [1] "Berberis.thunbergii_allData_RUN1_RF"
```

We didn't use psuedo-absence data for this walk through, but if we did, we can call it out by specifying "PA".

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = 'allData', run = NULL, algo = NULL)
```

Using "run" we can call out all models that computed a certain run (or combination of calibration and validation rows).
```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = NULL, algo = 'RF', run = NULL)

# Result: [1] "Berberis.thunbergii_allData_RUN1_RF"   "Berberis.thunbergii_allData_RUN2_RF"   "Berberis.thunbergii_allData_RUN3_RF"  
[4] "Berberis.thunbergii_allData_RUN4_RF"   "Berberis.thunbergii_allData_allRun_RF"
```

And finally, we can call out specific input models using "algo"

```
get_built_models(JB_Occurrence_Biomod_Model, full.name = NULL, PA = NULL, algo = NULL, run = 'RUN3')

# Result: [1] "Berberis.thunbergii_allData_RUN3_GLM"  "Berberis.thunbergii_allData_RUN3_RF"   "Berberis.thunbergii_allData_RUN3_GBM" 
[4] "Berberis.thunbergii_allData_RUN3_MARS" "Berberis.thunbergii_allData_RUN3_GAM" 
```

## Model Output Data

Here's how to find all the tabular output data.

### Predictions

Use get_predictions() to see the predictions for each built model. Adding "model.as.col = TRUE" makes each built model its own column instead of a row, which is helpful to compare predictions between the built models.

When converting the predictions into a data frame, I binded the columns contaning the coordinates and response variables to that the location of the predictions are evident.

```
get_predictions(JB_Occurrence_Biomod_Model)
get_predictions(JB_Occurrence_Biomod_Model, model.as.col = TRUE)

Occurrence_BioMod_Predictions <- as.data.frame(get_predictions(JB_Occurrence_Biomod_Model, model.as.col = TRUE))
Occurrence_BioMod_Predictions <- cbind(JB_Biomod_Data.Sorted, Occurrence_BioMod_Predictions)
View(Occurrence_BioMod_Predictions)
```
### Evaluations

get_evaluations() shows the values for the aforementioned evaluation matrics (BIAS, ACCURACY, KAPPA). The data frame not only shows the evaluation metrics for each built model, but it also creates columns for the data type, run, and algo, so you can compare evaluations across each of them.

```
get_evaluations(JB_Occurrence_Biomod_Model)

Occurrence_BioMod_Evaluations <- as.data.frame(get_evaluations(JB_Occurrence_Biomod_Model))
View(Occurrence_BioMod_Evaluations)
```

### Variable Importance

Finally, get_variables_importance() shows the variable importance for each of the explanatory variables, once again across the built models, data types, runs, and algos.

```
get_variables_importance(JB_Occurrence_Biomod_Model)

Occurrence_BioMod_VarImportance <- as.data.frame(get_variables_importance(JB_Occurrence_Biomod_Model))
View(Occurrence_BioMod_VarImportance)
```

## Model Visualizations

There are several ways to view the outputs of the model in "biomod2." THe first way is to make a box plot of the evaluation metrics for the model.

Similarly to the built model functions, we can organize and subset the box plots by the name of the built model (full.name), data type (PA), model type (algo), and run of data (run). You cna also look at both the calibration and the validation metrics.

```
bm_PlotEvalBoxplot(bm.out = JB_Occurrence_Biomod_Model,
                   dataset = 'calibration',
                   group.by = c('algo', 'algo'))

![Calibration Data Evaluations (algo/algo)]("C:/Users/km2695/YSE Dropbox/Kellen Moore/Kellen Thesis/Data & Code/RStudio/Repository/BerberisthunbergiiSDM/Visualizations/Rplot.png")
```