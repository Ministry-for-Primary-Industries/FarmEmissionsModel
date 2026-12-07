# Based on configuration in run_FEM.R, the model pipeline can override farm input data with default data (lookup_override_*.csv)
# Overrides are applied in pipeline step 2 (preprocessing), after StockRec_monthly_df is derived
# and before the complex validations for the overridden tables are run

# --- 1. Verify override params

local({
  override_params <- c("param_override_dairy_production", "param_override_effluent_structure_use")
  for (param in override_params) {
    value <- get(param)
    if (!is.logical(value) || length(value) != 1 || is.na(value)) {
      stop(paste0("Invalid value entered for '", param, "': must be TRUE or FALSE"))
    }
  }
})

# --- 2. Override functions

# helper: monthly mean count of Milking Cows Mature (StockRec_monthly_df only contains StockCount_mean > 0)

get_milking_cows_monthly <- function() {
  StockRec_monthly_df %>%
    filter(StockClass == "Milking Cows Mature") %>%
    select(Entity__PeriodEnd, Month, StockCount_mean)
}

# Dairy_Production override
# - lookup values are per cow per month, scaled by the monthly mean count of Milking Cows Mature
# - rows only exist for months Milking Cows Mature are present
# - if Effluent_Structure_Use is not also overridden, Milk_* values are 0 where the farm's Dairy_Shed_hrs_day is 0 (or not supplied)

override_Dairy_Production <- function() {

  out_df <- get_milking_cows_monthly() %>%
    inner_join(lookup_override_dairy_production_df, by = "Month") %>%
    mutate(
      Milk_Yield_Herd_L = Milk_Yield_L * StockCount_mean,
      Milk_Fat_Herd_kg = Milk_Fat_kg * StockCount_mean,
      Milk_Protein_Herd_kg = Milk_Protein_kg * StockCount_mean
    )

  if (!param_override_effluent_structure_use) {
    out_df <- out_df %>%
      left_join(
        Effluent_Structure_Use_df %>% select(Entity__PeriodEnd, Month, Dairy_Shed_hrs_day),
        by = c("Entity__PeriodEnd", "Month")
      ) %>%
      mutate(
        dairy_shed_used = replace_na(Dairy_Shed_hrs_day > 0, FALSE),
        Milk_Yield_Herd_L = ifelse(dairy_shed_used, Milk_Yield_Herd_L, 0),
        Milk_Fat_Herd_kg = ifelse(dairy_shed_used, Milk_Fat_Herd_kg, 0),
        Milk_Protein_Herd_kg = ifelse(dairy_shed_used, Milk_Protein_Herd_kg, 0)
      )
  }

  message("Input data override: Dairy_Production replaced with default data")

  out_df %>%
    mutate(Month = as.integer(Month)) %>%
    select(Entity__PeriodEnd, Month, Milk_Yield_Herd_L, Milk_Fat_Herd_kg, Milk_Protein_Herd_kg)
}

# Effluent_Structure_Use override
# - default rows for every month for all farms in FarmYear
# - default data dynamic adjustments:
#   - Dairy_Shed_hrs_day and Other_Structures_hrs_day are 0 for months Milking Cows Mature are not present
#   - Dairy_Shed_hrs_day is 0 for months with 0 (or no) Dairy_Production.Milk_Yield_Herd_L
# - applied after Dairy_Production override, so structure use is fitted to dairy production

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
