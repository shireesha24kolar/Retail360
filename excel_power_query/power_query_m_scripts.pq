// ============================================================================
// Retail360 - Power Query (M) Transformation Scripts
// Purpose: Clean, standardize, and model raw CSVs into Star Schema tables
// ============================================================================

// ----------------------------------------------------------------------------
// 1. dim_customers (from data/raw/customers_raw.csv)
// ----------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("data/raw/customers_raw.csv"), [Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    ChangedType = Table.TransformColumnTypes(PromotedHeaders, {
        {"customer_id", type text},
        {"customer_name", type text},
        {"segment", type text},
        {"region", type text},
        {"city", type text},
        {"signup_date", type date}
    }),
    // Trim leading/trailing whitespace and standardize casing
    TrimmedText = Table.TransformColumns(ChangedType, {
        {"customer_name", Text.Trim, type text},
        {"segment", each Text.Proper(Text.Trim(_)), type text},
        {"region", Text.Trim, type text},
        {"city", Text.Trim, type text}
    }),
    RemovedDuplicates = Table.Distinct(TrimmedText, {"customer_id"})
in
    RemovedDuplicates

// ----------------------------------------------------------------------------
// 2. dim_products (from data/raw/products_raw.csv)
// ----------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("data/raw/products_raw.csv"), [Delimiter=",", Columns=6, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    ChangedType = Table.TransformColumnTypes(PromotedHeaders, {
        {"product_id", type text},
        {"product_name", type text},
        {"category", type text},
        {"sub_category", type text},
        {"unit_cost", Currency.Type},
        {"unit_price", Currency.Type}
    }),
    TrimmedCategory = Table.TransformColumns(ChangedType, {
        {"category", Text.Trim, type text},
        {"sub_category", Text.Trim, type text},
        {"product_name", Text.Trim, type text}
    }),
    AddedUnitMargin = Table.AddColumn(TrimmedCategory, "unit_margin", each [unit_price] - [unit_cost], Currency.Type),
    RemovedDuplicates = Table.Distinct(AddedUnitMargin, {"product_id"})
in
    RemovedDuplicates

// ----------------------------------------------------------------------------
// 3. fact_sales (from data/raw/retail_sales_raw.csv)
// ----------------------------------------------------------------------------
let
    Source = Csv.Document(File.Contents("data/raw/retail_sales_raw.csv"), [Delimiter=",", Columns=12, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    // Standardize mixed date formats (MM/dd/yyyy and yyyy-MM-dd) using en-US culture
    ParsedDates = Table.TransformColumns(PromotedHeaders, {
        {"order_date", each Date.FromText(_, "en-US"), type date},
        {"ship_date", each Date.FromText(_, "en-US"), type date}
    }),
    ChangedTypes = Table.TransformColumnTypes(ParsedDates, {
        {"order_id", type text},
        {"ship_mode", type text},
        {"customer_id", type text},
        {"product_id", type text},
        {"quantity", Int64.Type},
        {"unit_price", Currency.Type},
        {"discount_rate", Percentage.Type},
        {"sales_amount", Currency.Type},
        {"total_cost", Currency.Type},
        {"profit", Currency.Type}
    }),
    TrimmedShipMode = Table.TransformColumns(ChangedTypes, {
        {"ship_mode", Text.Trim, type text}
    }),
    // Deduplicate order lines (12 duplicate rows in raw extract)
    RemovedDuplicates = Table.Distinct(TrimmedShipMode, {"order_id"}),
    // Add derived shipping lead time for fulfillment KPIs
    AddedShipDays = Table.AddColumn(RemovedDuplicates, "shipping_days", each Duration.Days([ship_date] - [order_date]), Int64.Type),
    FilteredValidSales = Table.SelectRows(AddedShipDays, each [quantity] > 0 and [sales_amount] >= 0)
in
    FilteredValidSales
