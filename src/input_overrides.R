# Based on configuration in run_FEM.R, the model pipeline can override effluent structure use with default data
# Overrides are applied in pipeline step 2 (preprocessing), after StockRec_monthly_df is derived

# --- 1. Verify override params

if (!is.logical(param_override_effluent_structure_use) || length(param_override_effluent_structure_use) != 1 || is.na(param_override_effluent_structure_use)) {
  stop("Invalid value entered for 'param_override_effluent_structure_use': must be TRUE or FALSE")
}  

# --- 2. Override functions

# helper: monthly mean count of Milking Cows Mature (StockRec_monthly_df only contains StockCount_mean > 0)

get_milking_cows_monthly <- function() {
  StockRec_monthly_df %>%
    filter(StockClass == "Milking Cows Mature") %>%
    select(Entity__PeriodEnd, Month, StockCount_mean)
}

# Effluent_Structure_Use override
# - default rows for every month for all farms in FarmYear
# - default data dynamic adjustments:
#   - Dairy_Shed_hrs_day and Other_Structures_hrs_day are 0 for months Milking Cows Mature are not present
#   - Dairy_Shed_hrs_day is 0 for months with 0 (or no) Dairy_Production.Milk_Yield_Herd_L

override_Effluent_Structure_Use <- function() {

  out_df <- FarmYear_df %>%
    distinct(Entity__PeriodEnd) %>%
    cross_join(lookup_override_effluent_structure_use_df) %>%
    left_join(
      get_milking_cows_monthly() %>% mutate(cows_present = TRUE) %>% select(-StockCount_mean),
      by = c("Entity__PeriodEnd", "Month")
    ) %>%
    left_join(
      Dairy_Production_df %>% select(Entity__PeriodEnd, Month, Milk_Yield_Herd_L),
      by = c("Entity__PeriodEnd", "Month")
    ) %>%
    mutate(
      cows_present = replace_na(cows_present, FALSE),
      milk_produced = replace_na(Milk_Yield_Herd_L > 0, FALSE),
      Dairy_Shed_hrs_day = ifelse(cows_present & milk_produced, Dairy_Shed_hrs_day, 0),
      Other_Structures_hrs_day = ifelse(cows_present, Other_Structures_hrs_day, 0)
    )

  message("Input data override: Effluent_Structure_Use replaced with default data")

  out_df %>%
    mutate(Month = as.integer(Month)) %>%
    select(Entity__PeriodEnd, Month, Dairy_Shed_hrs_day, Other_Structures_hrs_day)
}
