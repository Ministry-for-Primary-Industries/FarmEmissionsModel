# Based on configuration in run_FEM.R, enables the model pipeline to validate
# input farm data is consistent with FEM data specification

# 1. Verify and process param_validations----

param_validations <- local(
  
  {
    
    allowed_validations <- c(
      # Simple column rules:
      "val_FarmYear_column_rules",
      "val_StockRec_column_rules",
      "val_Fertiliser_column_rules",
      "val_Dairy_Production_column_rules",
      "val_Effluent_column_rules",
      "val_SuppFeed_DryMatter_column_rules",
      "val_BreedingValues_column_rules",
      "val_Breed_Allocation_column_rules",
      # Input-level complex rules:
      "val_FarmYear_input_complex_rules",
      "val_StockRec_input_complex_rules",
      "val_Fertiliser_input_complex_rules",
      "val_Dairy_Production_input_complex_rules",
      "val_Effluent_input_complex_rules",
      "val_SuppFeed_input_complex_rules",
      "val_BreedingValues_input_complex_rules",
      "val_Breed_Allocation_input_complex_rules",
      # Model-level complex rules:
      "val_StockLedger_StockCount_not_negative",
      "val_Dairy_Production_cows_present",
      "val_Effluent_Structure_Use_Month_complete",
      "val_Effluent_Structure_Use_cows_present",
      "val_Solid_Separator_Use_cows_present",
      "val_BreedingValues_StockClass_present",
      "val_Breed_Allocation_StockClass_present",
      "val_SuppFeed_DryMatter_Sector_present"
    )
    
    # load validations
    if(length(param_validations) == 0) {
      
      configured_validations <- param_validations
      
    } else if(identical(param_validations, "all")) {
      
      # set param_validations to all allowed
      configured_validations <- allowed_validations
      
    } else {
      
      # check param_validations are allowed
      
      invalid_validations <- setdiff(param_validations, allowed_validations)
      
      if(length(invalid_validations) > 0) {
        stop(paste0(
          "Invalid values entered for 'param_validations': ", paste(invalid_validations, collapse = ", ")
        ))
      }
      
      configured_validations <- param_validations
      
    }
    
    return(configured_validations)
    
  }
  
)

# 2. Simple validations (only relates to a single input column)----

# Allowed values lists

Territory_list <- unique(Primary_Farm_Class_by_Territory$Territory)
Primary_Farm_Class_list <- unique(Primary_Farm_Class_by_Territory$Primary_Farm_Class)
StockClass_list <- unique(StockClass_by_Sector$StockClass)
Transaction_Type_list <- unique(Transaction_Type$Transaction_Type)
Sector_list <- unique(StockClass_by_Sector$Sector)
Breed_list <- unique(Breeds$Breed)
Supplementary_Feed_list <- unique(Supplementary_Feed$Supplement)
Date_format <- "^\\d{4}-\\d{2}-\\d{2}$"

val_FarmYear_column_rules <- function() {
  
  if(nrow(FarmYear_df) > 0) {
    
    if(any(nchar(FarmYear_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, FarmYear_df$Period_Start))) {
      stop("Period_Start must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!grepl(Date_format, FarmYear_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!FarmYear_df$Territory %in% Territory_list)) {
      stop("Territory must be in Territory_list")
    }
    
    if(any(!FarmYear_df$Primary_Farm_Class %in% Primary_Farm_Class_list)) {
      stop("Primary_Farm_Class must be in Primary_Farm_Class_list")
    }
    
    if(any(!FarmYear_df$Solid_Separator_Use %in% c(TRUE, FALSE))) {
      stop("Solid_Separator_Use must be TRUE or FALSE")
    }
  }
  
}

val_Fertiliser_column_rules <- function() {
  
  if(nrow(Fertiliser_df) > 0) {
    
    if(any(nchar(Fertiliser_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, Fertiliser_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    numeric_cols <- c("N_Urea_Coated_t","N_Urea_Uncoated_t","N_NonUrea_SyntheticFert_t",
                      "N_OrganicFert_t","Lime_t","Dolomite_t")
    
    if(any(Fertiliser_df %>% select(all_of(numeric_cols)) %>% unlist() < 0)) {
      stop("All fertiliser numeric columns must be >= 0")
    }
  }
  
}

val_StockRec_OpeningBalance_column_rules <- function() {
  
  if(nrow(StockRec_OpeningBalance_df) > 0) {
    
    if(any(nchar(StockRec_OpeningBalance_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, StockRec_OpeningBalance_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!StockRec_OpeningBalance_df$StockClass %in% StockClass_list)) {
      stop("StockClass must be in StockClass_list")
    }
    
    if(any(StockRec_OpeningBalance_df$Opening_Balance < 1)) {
      stop("Opening_Balance must be >= 1")
    }
  }
  
}

val_StockRec_BirthsDeaths_column_rules <- function() {
  
  if(nrow(StockRec_BirthsDeaths_df) > 0) {
    
    if(any(nchar(StockRec_BirthsDeaths_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, StockRec_BirthsDeaths_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!StockRec_BirthsDeaths_df$Month %in% 1:12)) {
      stop("Month must be between 1 and 12")
    }
    
    if(any(!StockRec_BirthsDeaths_df$StockClass %in% StockClass_list)) {
      stop("StockClass must be in StockClass_list")
    }
    
    if(any(StockRec_BirthsDeaths_df$Births < 0)) {
      stop("Births must be >= 0")
    }
    
    if(any(StockRec_BirthsDeaths_df$Deaths < 0)) {
      stop("Deaths must be >= 0")
    }
  }
  
}

val_StockRec_Movements_column_rules <- function() {
  
  if(nrow(StockRec_Movements_df) > 0) {
    
    if(any(nchar(StockRec_Movements_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, StockRec_Movements_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!grepl(Date_format, StockRec_Movements_df$Transaction_Date))) {
      stop("Transaction_Date must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!StockRec_Movements_df$StockClass %in% StockClass_list)) {
      stop("StockClass must be in StockClass_list")
    }
    
    if(any(!StockRec_Movements_df$Transaction_Type %in% Transaction_Type_list)) {
      stop("Transaction_Type must be in Transaction_Type_list")
    }
    
    if(any(StockRec_Movements_df$Stock_Count < 1)) {
      stop("Stock_Count must be >= 1")
    }
  }
  
}

val_Dairy_Production_column_rules <- function() {
  
  if(nrow(Dairy_Production_df) > 0) {
    
    if(any(nchar(Dairy_Production_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, Dairy_Production_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!Dairy_Production_df$Month %in% 1:12)) {
      stop("Month must be between 1 and 12")
    }
    
    numeric_cols <- c("Milk_Yield_Herd_L","Milk_Fat_Herd_kg","Milk_Protein_Herd_kg")
    
    if(any(Dairy_Production_df %>% select(all_of(numeric_cols)) %>% unlist() < 0)) {
      stop("Milk production values must be >= 0")
    }
  }
  
}

val_Breed_Allocation_column_rules <- function() {
  
  if(nrow(Breed_Allocation_df) > 0) {
    
    if(any(nchar(Breed_Allocation_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, Breed_Allocation_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!Breed_Allocation_df$Sector %in% Sector_list)) {
      stop("Sector must be in Sector_list")
    }
    
    if(any(!Breed_Allocation_df$Breed %in% Breed_list)) {
      stop("Breed must be in Breed_list")
    }
    
    if(any(Breed_Allocation_df$Breed_Allocation < 0 | Breed_Allocation_df$Breed_Allocation > 1)) {
      stop("Breed_Allocation must be between 0 and 1")
    }
  }
  
}

val_Effluent_Structure_Use_column_rules <- function() {
  
  if(nrow(Effluent_Structure_Use_df) > 0) {
    
    if(any(nchar(Effluent_Structure_Use_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, Effluent_Structure_Use_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!Effluent_Structure_Use_df$Month %in% 1:12)) {
      stop("Month must be between 1 and 12")
    }
    
    if(any(Effluent_Structure_Use_df$Dairy_Shed_hrs_day < 0 | Effluent_Structure_Use_df$Dairy_Shed_hrs_day > 24)) {
      stop("Dairy_Shed_hrs_day must be between 0 and 24")
    }
    
    if(any(Effluent_Structure_Use_df$Other_Structures_hrs_day < 0 | Effluent_Structure_Use_df$Other_Structures_hrs_day > 24)) {
      stop("Other_Structures_hrs_day must be between 0 and 24")
    }
  }
  
}

val_Effluent_EcoPond_Treatments_column_rules <- function() {
  
  if(nrow(Effluent_EcoPond_Treatments_df) > 0) {
    
    if(any(nchar(Effluent_EcoPond_Treatments_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, Effluent_EcoPond_Treatments_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!grepl(Date_format, Effluent_EcoPond_Treatments_df$Treatment_Date))) {
      stop("Treatment_Date must be ISO8601 YYYY-MM-DD")
    }
  }
  
}

val_SuppFeed_DryMatter_column_rules <- function() {
  
  if(nrow(SuppFeed_DryMatter_df) > 0) {
    
    if(any(nchar(SuppFeed_DryMatter_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, SuppFeed_DryMatter_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!SuppFeed_DryMatter_df$Supplement %in% Supplementary_Feed_list)) {
      stop("Supplement must be in Supplementary_Feed_list")
    }
    
    if(any(SuppFeed_DryMatter_df$Dry_Matter_t < 0)) {
      stop("Dry_Matter_t must be >= 0")
    }
    
    allocation_cols <- c("Beef_Allocation","Dairy_Allocation","Deer_Allocation","Sheep_Allocation")
    
    if(any(SuppFeed_DryMatter_df %>% select(all_of(allocation_cols)) %>% unlist() < 0 |
           SuppFeed_DryMatter_df %>% select(all_of(allocation_cols)) %>% unlist() > 1)) {
      stop("All allocation columns must be between 0 and 1")
    }
  }
  
}

val_BreedingValues_column_rules <- function() {
  
  if(nrow(BreedingValues_df) > 0) {
    
    if(any(nchar(BreedingValues_df$Entity_ID) > 32)) {
      stop("Entity_ID must be <= 32 characters")
    }
    
    if(any(!grepl(Date_format, BreedingValues_df$Period_End))) {
      stop("Period_End must be ISO8601 YYYY-MM-DD")
    }
    
    if(any(!BreedingValues_df$StockClass %in% StockClass_list)) {
      stop("StockClass must be in StockClass_list")
    }
    
    if(any(BreedingValues_df$BV_aCH4 < -0.4 | BreedingValues_df$BV_aCH4 > 1)) {
      stop("BV_aCH4 must be between -0.4 and 1")
    }
  }
  
}


# 3. Complex validations that require other model inputs----

## Generic validation functions----

val_input_df_farm_in_farmyear <- function(input_df, error_message_modifier) {
  farms_not_in_farmyear <- setdiff(input_df %>% 
                                     pull(Entity__PeriodEnd) %>% 
                                     unique(),
                                   FarmYear_df %>% 
                                     pull(Entity__PeriodEnd))
  
  if(length(farms_not_in_farmyear) > 0) {
    stop(paste0("The following farms with ", error_message_modifier, " are not found in FarmYear: ", 
                paste(farms_not_in_farmyear, collapse = ", ")))
  }
}

val_input_df_column_unique <- function(df, column, df_name, column_name) {
  duplicated_column_df <- df %>% 
    group_by(Entity__PeriodEnd, {{column}}) %>% 
    summarise(n = n(),
              .groups = "drop") %>% 
    filter(n > 1) %>% 
    mutate(column__n = paste(n, {{column}})) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(column__n = paste(column__n, collapse = "; "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__column__n = paste0(Entity__PeriodEnd, " (", column__n, ")"))
  
  if(nrow(duplicated_column_df) > 0) {
    stop(paste0("The following farms with ", df_name, " have duplicate ", column_name, " (not unique): ", 
                paste(duplicated_column_df$Entity__PeriodEnd__column__n, collapse = ", ")))
  }
}

val_input_df_farm_unique <- function(df, df_name) {
  duplicated_farms <- df %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(n = n(),
              .groups = "drop") %>% 
    filter(n > 1) %>% 
    mutate(Entity__PeriodEnd__n = paste0(Entity__PeriodEnd, " (", n, ")")) %>% 
    pull(Entity__PeriodEnd__n)
  
  if(length(duplicated_farms) > 0) {
    stop(paste0("The following farms in ", df_name, " have duplicates (not unique): ", 
                paste(duplicated_farms, collapse = ", ")))
  }
}

## FarmYear input-level validations----

val_FarmYear_PeriodEnd_monthend <- function() {
  periodend_not_monthend <- FarmYear_df %>% 
    filter(Period_End != ceiling_date(Period_End, "month") - days(1)) %>% 
    pull(Entity__PeriodEnd)
  
  if(length(periodend_not_monthend) > 0) {
    stop(paste0("The following farms' period end do not fall on a month end: ", 
                periodend_not_monthend))
  }
}

val_FarmYear_PeriodEnd_1year <- function() {
  periodend_not_1year <- FarmYear_df %>% 
    filter(Period_End != Period_Start + years(1) - days(1)) %>% 
    pull(Entity__PeriodEnd)
  
  if(length(periodend_not_1year) > 0) {
    stop(paste0("The following farms' period end are not 1 year (inclusive) from period start: ", 
                periodend_not_1year))
  }
}

val_FarmYear_Primary_Farm_Class_in_region <- function() {
  invalid_primary_farm_class <- FarmYear_df %>% 
    filter(is.na(N_Urine_Flattish_pct)) %>%  # proxy indicator for rows without a match in lookup_slopeFactors_df
    group_by(Entity__PeriodEnd) %>% 
    summarise(Primary_Farm_Class = paste(Primary_Farm_Class, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Primary_Farm_Class = paste0(Entity__PeriodEnd, " (", Primary_Farm_Class, ")")) %>% 
    pull(Entity__PeriodEnd__Primary_Farm_Class)
  
  if(length(invalid_primary_farm_class) > 0) {
    stop(paste0("The following farms have Primary_Farm_Class that does not map to Territory: ", 
                paste(invalid_primary_farm_class, collapse = ", ")))
  }
}

val_FarmYear_Solid_Separator_Use_eff_structure_used <- function() {
  farms_invalid_solid_separator_use_structure <- setdiff(FarmYear_df %>% 
                                                           filter(Solid_Separator_Use) %>% 
                                                           pull(Entity__PeriodEnd),
                                                         Effluent_Structure_Use_df %>%
                                                           group_by(Entity__PeriodEnd) %>% 
                                                           summarise(Structures_hrs_day = sum(Structures_hrs_day),
                                                                     .groups = "drop") %>% 
                                                           filter(Structures_hrs_day > 0) %>% 
                                                           pull(Entity__PeriodEnd))
  
  if(length(farms_invalid_solid_separator_use_structure) > 0) {
    stop(paste0("The following farms use solid separators but do not use effluent structures:", 
                paste(farms_invalid_solid_separator_use_structure, collapse = ", ")))
  }
}

val_FarmYear_Solid_Separator_Use_no_EcoPond <- function() {
  farms_invalid_solid_separator_use_ecopond <- setdiff(FarmYear_df %>% 
                                                         filter(Solid_Separator_Use) %>% 
                                                         pull(Entity__PeriodEnd),
                                                       Effluent_EcoPond_Treatments_df %>%
                                                         pull(Entity__PeriodEnd) %>% 
                                                         unique())
  
  
  if(length(farms_invalid_solid_separator_use_ecopond) > 0) {
    stop(paste0("The following farms that use solid separators also use EcoPond:", 
                paste(farms_invalid_solid_separator_use_ecopond, collapse = ", ")))
  }
}

## StockRec input-level validations----

###  StockRec_OpeningBalance_df----

val_StockRec_OB_no_newborn <- function() {
  stockclass_newborn_df <- StockRec_OpeningBalance_df %>% 
    filter(StockClass %in% stockClassList_newborns) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(StockClass = paste(StockClass, collapse = ", "),
              .groups = "drop") %>%
    mutate(Entity__PeriodEnd__StockClass = paste0(Entity__PeriodEnd, " (", StockClass, ")"))
  
  if(nrow(stockclass_newborn_df) > 0) {
    stop(paste0("The following farms have newborns in the opening balance:", 
                paste(stockclass_newborn_df$Entity__PeriodEnd__StockClass, collapse = ", ")))
  }
}

### StockRec_BirthsDeaths_df----

val_StockRec_BD_stockclass_unique <- function() {
  duplicated_column_df <- StockRec_BirthsDeaths_df %>% 
    group_by(Entity__PeriodEnd, Month, StockClass) %>% 
    summarise(n = n(),
              .groups = "drop") %>% 
    filter(n > 1) %>% 
    mutate(StockClass__n = paste(n, StockClass)) %>% 
    group_by(Entity__PeriodEnd, Month) %>% 
    summarise(Month__StockClass__n = paste(Month, "-", StockClass__n),
              .groups = "drop") %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month__StockClass__n = paste(Month__StockClass__n, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month__StockClass__n = paste0(Entity__PeriodEnd, " (", Month__StockClass__n, ")"))
  
  if(nrow(duplicated_column_df) > 0) {
    stop(paste0("The following farms with births and deaths have duplicate stock classes (not unique) in some months: ", 
                paste(duplicated_column_df$Entity__PeriodEnd__Month__StockClass__n, collapse = ", ")))
  }
}

val_StockRec_BD_stockclass_newborn <- function() {
  nonnewborn_births_df <- StockRec_BirthsDeaths_df %>% 
    filter(Births >= 1,
           !StockClass %in% stockClassList_newborns) %>% 
    select(Entity__PeriodEnd, StockClass) %>% 
    distinct() %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(StockClass = paste(StockClass, collapse = ", ")) %>% 
    mutate(Entity__PeriodEnd__StockClass = paste0(Entity__PeriodEnd, " (", StockClass, ")"))
  
  if(nrow(nonnewborn_births_df) > 0) {
    stop(paste0("The following farms have birth records for non-newborn stock classes: ", 
                paste(nonnewborn_births_df$Entity__PeriodEnd__StockClass, collapse = ", ")))
  }
}

### StockRec_Movements_df----

val_StockRec_Movements_date_valid <- function() {
  invalid_transaction_date <- StockRec_Movements_df %>% 
    filter(Transaction_Date > Period_End | Transaction_Date < Period_End - years(1) + days(1)) %>% 
    select(Entity__PeriodEnd, Transaction_Date) %>% 
    distinct() %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Transaction_Date = paste(Transaction_Date, collapse = ", ")) %>% 
    mutate(Entity__PeriodEnd__Transaction_Date = paste0(Entity__PeriodEnd, " (", Transaction_Date, ")"))
  
  if(nrow(invalid_transaction_date) > 0) {
    stop(paste0("The following farms have tansaction dates (movements) that are outside the reporting period: ", 
                invalid_transaction_date$Entity__PeriodEnd__Transaction_Date))
  }
}

## Dairy_Production input-level validations----

val_Dairy_Production_values_0 <- function() {
  non0_fat_protein <- Dairy_Production_df %>% 
    mutate(non0_fat_protein = ifelse(Milk_Fat_Herd_kg != 0 | Milk_Protein_Herd_kg != 0, TRUE, FALSE)) %>% 
    filter(Milk_Yield_Herd_L == 0,
           non0_fat_protein) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(non0_fat_protein) > 0) {
    stop(paste0("The following farms have values for fat and protein during months with 0 dairy production: ", 
                paste(non0_fat_protein$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

val_Dairy_Production_values_valid <- function() {
  invalid_fat_protein <- Dairy_Production_df %>% 
    mutate(fat_protein_limit = 0.15 * Milk_Yield_Herd_L,
           invalid_fat_protein = ifelse(Milk_Fat_Herd_kg > fat_protein_limit | Milk_Protein_Herd_kg > fat_protein_limit, TRUE, FALSE)) %>% 
    filter(invalid_fat_protein) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(invalid_fat_protein) > 0) {
    stop(paste0("The following farms have fat and protein that are higher than 15% of milk yield in some months: ", 
                paste(invalid_fat_protein$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

val_Dairy_Production_yield_0 <- function() {
  non0_milk_yield <- setdiff(Dairy_Production_df %>% 
                               filter(Milk_Yield_Herd_L > 0) %>% 
                               select(Entity__PeriodEnd, Month),
                             Effluent_Structure_Use_df %>% 
                               filter(Dairy_Shed_hrs_day > 0) %>% 
                               select(Entity__PeriodEnd, Month)) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(non0_milk_yield) > 0) {
    stop(paste0("The following farms have milk production in some months but dairy sheds weren't used: ", 
                paste(non0_milk_yield$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

val_Dairy_Production_yield_non0 <- function() {
  no_milk_yield <- setdiff(Effluent_Structure_Use_df %>% 
                             filter(Dairy_Shed_hrs_day > 0) %>% 
                             select(Entity__PeriodEnd, Month),
                           Dairy_Production_df %>% 
                             filter(Milk_Yield_Herd_L > 0) %>% 
                             select(Entity__PeriodEnd, Month)) %>%
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(no_milk_yield) > 0) {
    stop(paste0("The following farms have no milk production in some months but dairy sheds were used: ", 
                paste(no_milk_yield$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

## SuppFeed_DryMatter input-level validations----

val_SuppFeed_DryMatter_allocation_sum1 <- function() {
  supplement_allocation_not1 <- SuppFeed_DryMatter_df %>% 
    mutate(Allocation = Beef_Allocation + Dairy_Allocation + Sheep_Allocation + Deer_Allocation) %>% 
    filter(Allocation < 0.999 | Allocation > 1.001,
           Dry_Matter_t > 0) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Supplement = paste(Supplement, collapse = "; "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Supplement = paste0(Entity__PeriodEnd, " (", Supplement, ")")) %>% 
    pull(Entity__PeriodEnd__Supplement)
  
  if(length(supplement_allocation_not1) > 0) {
    stop(paste0("The following farms have supplementary feed allocation that does not sum up to 1:", 
                paste(supplement_allocation_not1, collapse = ", ")))
  }
}

val_SuppFeed_DryMatter_allocation_not0 <- function() {
  supplement_allocation_not0 <- SuppFeed_DryMatter_df %>% 
    mutate(Allocation = Beef_Allocation + Dairy_Allocation + Sheep_Allocation + Deer_Allocation) %>% 
    filter(Allocation > 0,
           Dry_Matter_t == 0) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Supplement = paste(Supplement, collapse = "; "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Supplement = paste0(Entity__PeriodEnd, " (", Supplement, ")")) %>% 
    pull(Entity__PeriodEnd__Supplement)
  
  if(length(supplement_allocation_not0) > 0) {
    stop(paste0("The following farms have supplementary feed allocation but Dry_Matter_t is 0:", 
                paste(supplement_allocation_not0, collapse = ", ")))
  }
}

## Breed_Allocation input-level validations----

val_Breed_Allocation_sum1 <- function() {
  breed_allocation_not1 <- Breed_Allocation_df %>% 
    group_by(Entity__PeriodEnd, Sector) %>% 
    summarise(Breed_Allocation = sum(Breed_Allocation),
              .groups = "drop") %>% 
    filter(Breed_Allocation < 0.999 | Breed_Allocation > 1.001) %>% 
    pull(Entity__PeriodEnd)
  
  if(length(breed_allocation_not1) > 0) {
    stop(paste0("The following farms have breed allocation that does not sum up to 1:", 
                paste(breed_allocation_not1, collapse = ", ")))
  }
}

## Effluent input-level validations----

### Effluent_EcoPond_Treatments_df----
val_EcoPond_Treatments_in_farmyear <- function() {
  farms_not_in_farmyear <- setdiff(Effluent_EcoPond_Treatments_df %>% 
                                     pull(Entity__PeriodEnd) %>% 
                                     unique(),
                                   FarmYear_df %>% 
                                     filter(!Solid_Separator_Use) %>% 
                                     pull(Entity__PeriodEnd))
  
  if(length(farms_not_in_farmyear) > 0) {
    stop(paste0("The following farms with EcoPond treatments are not found in FarmYear or used Solid Separators in the same period:", 
                paste(farms_not_in_farmyear, collapse = ", ")))
  }
}

val_EcoPond_Treatments_2years_to_periodend <- function() {
  
  treatmentdate_not_2years <- Effluent_EcoPond_Treatments_df %>% 
    filter(Treatment_Date < Period_End - years(2) + days(1) | Treatment_Date > Period_End) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Treatment_Date = paste(Treatment_Date, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Treatment_Date = paste0(Entity__PeriodEnd, "(", Treatment_Date, ")")) %>% 
    pull(Entity__PeriodEnd__Treatment_Date)
  
  if(length(treatmentdate_not_2years) > 0) {
    stop(paste0("Some treatment dates from the following farms are not within the 2 years prior to Period_End: ", 
                paste(treatmentdate_not_2years)))
  }
}

### Effluent_Structure_Use_df----

val_Effluent_Structure_hrsday_max24 <- function() {
  structure_hrsday_over24 <- Effluent_Structure_Use_df %>% 
    filter(Structures_hrs_day >= 24) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")")) %>% 
    pull(Entity__PeriodEnd__Month)
  
  if(length(structure_hrsday_over24) > 0) {
    stop(paste0("The following farms have time in off-paddock structures exceeding 24 hrs per day in some months: ", 
                paste(structure_hrsday_over24, collapse = ", ")))
  }
}

val_Effluent_Structure_dairyshed_hrsday_0 <- function() {
  non0_dairyshed_hrs <- setdiff(Effluent_Structure_Use_df %>%
                                  filter(Dairy_Shed_hrs_day > 0) %>% 
                                  select(Entity__PeriodEnd, Month),
                                Dairy_Production_df %>% 
                                  filter(Milk_Yield_Herd_L > 0) %>% 
                                  select(Entity__PeriodEnd, Month)) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(non0_dairyshed_hrs) > 0) {
    stop(paste0("The following farms used dairy sheds in some months with no milk production: ", 
                paste(non0_dairyshed_hrs$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

val_Effluent_Structure_dairyshed_hrsday_non0 <- function() {
  no_dairyshed_hrs <- setdiff(Dairy_Production_df %>%
                                filter(Milk_Yield_Herd_L > 0) %>%
                                select(Entity__PeriodEnd, Month), 
                              Effluent_Structure_Use_df %>%
                                filter(Dairy_Shed_hrs_day > 0) %>%
                                select(Entity__PeriodEnd, Month)) %>% 
    group_by(Entity__PeriodEnd) %>% 
    summarise(Month = paste(Month, collapse = ", "),
              .groups = "drop") %>% 
    mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (", Month, ")"))
  
  if(nrow(no_dairyshed_hrs) > 0) {
    stop(paste0("The following farms did not use dairy sheds in some months with milk production: ", 
                paste(no_dairyshed_hrs$Entity__PeriodEnd__Month, collapse = ", ")))
  }
}

# 4. Complex validations that require R model preproc----

# Verify daily stock rec is never negative
# this occurs when input data for a farm has a stock outflow transaction (sale, death etc.) which exceeds current stock count. 

val_StockLedger_StockCount_not_negative <- function() {
  
  if (nrow(StockLedger_df) > 0) {
    
    negative_stockcount_newborns_altadjusted_df <- StockLedger_df %>% 
      # derive new stock ledger with newborns alternatively adjusted as below:
      # create new Transaction_Date_altadj which simply sets births to first day of month
      # these alternatively adjusted births are referenced from Transaction_Date (farm birth date) rather than adjusted birthdate in the StockLedger_df
      # this catches scenarios not caught by the standard adjustment e.g.: first newborn transaction in StockLedger is a sale before any births occur
      # while permitting situations like: first 2 transactions for a stockclass as e.g.: 100 births in August and selling 100 before mid August
      # note in pre-processing, standard adjustment transfers all birthed newborn births/deaths/movements dates before Farm_Birthdate_max to Farm_Birthdate_mean
      mutate(Transaction_Date_adj = case_when(StockClass %in% stockClassList_newborns ~ Transaction_Date,
                                              TRUE ~ Transaction_Date_adj),
             Transaction_Date_adj = case_when(StockClass %in% stockClassList_newborns & Transaction_Type == "Births" ~ floor_date(Transaction_Date, unit = "month"),
                                              TRUE ~ Transaction_Date_adj)) %>% 
      group_by(Entity__PeriodEnd, StockClass, Date = Transaction_Date_adj) %>%
      summarise(Stock_Change = sum(Stock_Count), .groups = "drop") %>% 
      mutate(Stock_Change = replace_na(Stock_Change, 0)) %>%
      group_by(Entity__PeriodEnd, StockClass) %>%
      mutate(StockCount_day = cumsum(Stock_Change)) %>% 
      # find the first offending row
      filter(StockCount_day < 0) %>%
      slice(1) %>% 
      mutate(Entity__PeriodEnd__StockClass__Date = paste0(Entity__PeriodEnd, " (on ", Date, " for ", StockClass, ")"))
    
    if(nrow(negative_stockcount_newborns_altadjusted_df) > 0) {
      stop(paste0("Derived daily StockCount negative on the following farms, first observed for the specified StockClass: ",
                  paste(negative_stockcount_newborns_altadjusted_df$Entity__PeriodEnd__StockClass__Date, collapse = ", "), 
                  ". Stock outflows (e.g. sales, deaths) on this date exceed stock on farm."),
           call. = FALSE)
    }
    
  }
  
}


# Verify Milking Cows are present in all months dairy milk is produced

val_Dairy_Production_cows_present <- function() {
  
  if(any(Dairy_Production_df$Milk_Yield_Herd_L > 0, na.rm = TRUE)) {
    
    months_milk_produced_no_cows_df <- setdiff(Dairy_Production_df %>%
                                                 filter(Milk_Yield_Herd_L > 0) %>%
                                                 select(Entity__PeriodEnd, Month), 
                                               StockRec_monthly_df %>%
                                                 filter(StockClass == "Milking Cows Mature",
                                                        StockCount_mean > 0) %>%
                                                 select(Entity__PeriodEnd, Month)) %>% 
      group_by(Entity__PeriodEnd) %>% 
      summarise(Month = paste(Month, collapse = ", "),
                .groups = "drop") %>% 
      mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (Month ", Month, ")"))
    
    if(nrow(months_milk_produced_no_cows_df) > 0) {
      stop(paste0("Milking Cows not present on the following farms in the calendar months dairy milk was produced: ", 
                  paste(months_milk_produced_no_cows_df$Entity__PeriodEnd__Month, collapse = ", ")))
    }
    
  }
  
}


# Verify that effluent structures are used (or a 0 input is provided) if there are milking cows on the farm for a particular month

val_Effluent_Structure_Use_Month_complete <- function() {
  
  if(any(StockRec_monthly_df[which(StockRec_monthly_df$StockClass == "Milking Cows Mature"), ]$StockCount_mean > 0, na.rm = TRUE)) {
    
    months_cows_present_no_structures_df <- setdiff(StockRec_monthly_df %>%
                                                      filter(StockClass == "Milking Cows Mature",
                                                             StockCount_mean > 0) %>%
                                                      select(Entity__PeriodEnd, Month),
                                                    Effluent_Structure_Use_df %>%
                                                      select(Entity__PeriodEnd, Month)) %>%
      group_by(Entity__PeriodEnd) %>% 
      summarise(Month = paste(Month, collapse = ", "),
                .groups = "drop") %>% 
      mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (Month ", Month, ")"))
    
    if(nrow(months_cows_present_no_structures_df) > 0) {
      stop(paste0("No Effluent_Structure_Use input rows (including 0 inputs) found on months where Milking Cows were present on the following farms: ", 
                  paste(months_cows_present_no_structures_df$Entity__PeriodEnd__Month, collapse = ", ")))
    }
    
  }
  
}


# Verify that effluent structures are not used (0 input or not provided) if there are no milking cows on the farm for a particular month
# prerequisite input-level validations: Effluent_Structure_Use_df$Month is unique within Entity_ID and Period_End and is an element of c(1:12)

val_Effluent_Structure_Use_cows_present <- function() {
  
  if(any(Effluent_Structure_Use_df$Structures_hrs_day > 0, na.rm = TRUE)) {
    
    months_structure_used_no_cows_df <- setdiff(Effluent_Structure_Use_df %>%
                                                  filter(Structures_hrs_day > 0) %>% 
                                                  select(Entity__PeriodEnd, Month),
                                                StockRec_monthly_df %>%
                                                  filter(StockClass == "Milking Cows Mature",
                                                         StockCount_mean > 0) %>%
                                                  select(Entity__PeriodEnd, Month)) %>%
      group_by(Entity__PeriodEnd) %>% 
      summarise(Month = paste(Month, collapse = ", "),
                .groups = "drop") %>% 
      mutate(Entity__PeriodEnd__Month = paste0(Entity__PeriodEnd, " (Month ", Month, ")"))
    
    if(nrow(months_structure_used_no_cows_df) > 0) {
      stop(paste0("Milking Cows not present on some months on the following farms where effluent structures were used: ", 
                  paste(months_structure_used_no_cows_df$Entity__PeriodEnd__Month, collapse = ", ")))
    }
    
  }
  
}


# Verify that solid separators are not used if there are no milking cows on the farm

val_Solid_Separator_Use_cows_present <- function() {
  
  if(any(FarmYear_df$Solid_Separator_Use, na.rm = TRUE)) {
    
    months_solid_separator_used_no_cows <- setdiff(FarmYear_df %>%
                                                     filter(Solid_Separator_Use) %>% 
                                                     pull(Entity__PeriodEnd),
                                                   StockRec_monthly_df %>%
                                                     filter(StockClass == "Milking Cows Mature",
                                                            StockCount_mean > 0) %>%
                                                     pull(Entity__PeriodEnd) %>% 
                                                     unique())
    
    if(length(months_solid_separator_used_no_cows) > 0) {
      stop(paste0("Milking Cows not present on the following farms where solid separator was used: ", 
                  paste(months_solid_separator_used_no_cows, collapse = ", ")))
    }
    
  }
  
}


# Verify that stock is present on the farm if breeding values are provided for that StockClass

val_BreedingValues_StockClass_present <- function() {
  
  if(nrow(BreedingValues_df) > 0) {
    
    stockclass_with_bv_no_stock_df <- setdiff(BreedingValues_df %>% 
                                                select(Entity__PeriodEnd, StockClass),
                                              StockRec_monthly_df %>%
                                                filter(StockCount_mean > 0) %>%
                                                select(Entity__PeriodEnd, StockClass) %>% 
                                                distinct()) %>% 
      group_by(Entity__PeriodEnd) %>% 
      summarise(StockClass = paste(StockClass, collapse = ", "),
                .groups = "drop") %>% 
      mutate(Entity__PeriodEnd__StockClass = paste0(Entity__PeriodEnd, " (StockClass: ", StockClass, ")"))
    
    if(nrow(stockclass_with_bv_no_stock_df) > 0) {
      stop(paste0("BVs for some StockClass are provided but there are no stock on the following farms: ", 
                  paste(stockclass_with_bv_no_stock_df$Entity__PeriodEnd__StockClass, collapse = ", ")))
    }
    
  }
  
}


# Verify that female dairy StockClass are present on the farm if breed allocation are provided

val_Breed_Allocation_StockClass_present <- function() {
  
  if(nrow(Breed_Allocation_df) > 0) {
    
    farms_with_breed_allocation_no_stock <- setdiff(Breed_Allocation_df %>% 
                                                      pull(Entity__PeriodEnd) %>% 
                                                      unique(),
                                                    StockRec_monthly_df %>%
                                                      filter(StockClass %in% c("Dairy Heifers R1", "Dairy Heifers R2", "Milking Cows Mature"),
                                                             StockCount_mean > 0) %>%
                                                      pull(Entity__PeriodEnd) %>% 
                                                      unique())
                                                              
    if(length(farms_with_breed_allocation_no_stock) > 0) {
      stop(paste0("Breed allocation for the following farms are provided but there are no female dairy StockClass present: ", 
                  paste(farms_with_breed_allocation_no_stock, collapse = ", ")))
    }
    
  }
  
}


# Verify stock for a given sector is present for any allocated supplementary feed

val_SuppFeed_DryMatter_Sector_present <-function() {
  
  if(any(SuppFeed_DryMatter_df$Dry_Matter_t > 0, na.rm = TRUE)) {
    
    sectors_fed_supps_without_stock_df <- setdiff(SuppFeed_DryMatter_df %>%
                                                    select(Entity__PeriodEnd, Beef_Allocation, Dairy_Allocation, Deer_Allocation, Sheep_Allocation) %>% 
                                                    gather(key = "Sector", value = "Allocation", Beef_Allocation, Dairy_Allocation, Deer_Allocation, Sheep_Allocation) %>% 
                                                    mutate(Sector = gsub('.{11}$', '', Sector)) %>% 
                                                    group_by(Entity__PeriodEnd, Sector) %>% 
                                                    summarise(Allocation = sum(Allocation),
                                                              .groups = "drop") %>% 
                                                    filter(Allocation > 0) %>%
                                                    select(Entity__PeriodEnd, Sector), 
                                                  livestock_precalc_df %>%
                                                    select(Entity__PeriodEnd, Sector) %>%
                                                    distinct()) %>% 
      group_by(Entity__PeriodEnd) %>% 
      summarise(Sector = paste(Sector, collapse = ", "),
                .groups = "drop") %>% 
      mutate(Entity__PeriodEnd__Sector = paste0(Entity__PeriodEnd, " (", Sector, ")"))
    
    if(nrow(sectors_fed_supps_without_stock_df) > 0) {
      stop(paste0("The following farms have sectors with supplementary feed allocated but no stock present: ", 
                  paste(sectors_fed_supps_without_stock_df$Entity__PeriodEnd__Sector, collapse = ", ")))
    }
    
  }
  
}