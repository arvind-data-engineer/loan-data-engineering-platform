
"""
Automated Data Quality Tests
Project: Loan Data Engineering Platform
Author: Arvind Chauhan

Run after executing the main Databricks pipeline.
"""

from pyspark.sql import functions as F


SCHEMA = "training.loan_project"


def assert_empty(df, test_name):
    """Fail when invalid records are found."""
    count = df.limit(1).count()

    if count > 0:
        raise AssertionError(f"FAILED: {test_name}")

    print(f"PASSED: {test_name}")


def check_table_exists(spark, table_name):
    full_name = f"{SCHEMA}.{table_name}"

    if not spark.catalog.tableExists(full_name):
        raise AssertionError(f"Missing table: {full_name}")

    print(f"PASSED: Table exists - {full_name}")


def run_data_quality_tests(spark):

    print("=" * 60)
    print("STARTING LOAN DATA QUALITY TESTS")
    print("=" * 60)

    # 1. Verify required tables
    required_tables = [
        "silver_customers",
        "silver_loans",
        "silver_payments",
        "gold_customer_360",
        "gold_loan_portfolio",
        "dim_customer_scd2"
    ]

    for table in required_tables:
        check_table_exists(spark, table)

    # Load datasets
    customers = spark.table(f"{SCHEMA}.silver_customers")
    loans = spark.table(f"{SCHEMA}.silver_loans")
    payments = spark.table(f"{SCHEMA}.silver_payments")
    gold = spark.table(f"{SCHEMA}.gold_customer_360")
    scd = spark.table(f"{SCHEMA}.dim_customer_scd2")

    # 2. Customer primary key validation
    assert_empty(
        customers.filter(F.col("customer_id").isNull()),
        "Customer ID should not be NULL"
    )

    assert_empty(
        customers.groupBy("customer_id")
        .count().filter(F.col("count") > 1),
        "Duplicate customer IDs"
    )

    # 3. Loan validation
    assert_empty(
        loans.filter(F.col("loan_id").isNull()),
        "Loan ID should not be NULL"
    )

    assert_empty(
        loans.groupBy("loan_id")
        .count().filter(F.col("count") > 1),
        "Duplicate loan IDs"
    )

    assert_empty(
        loans.filter(
            F.col("loan_amount").isNull() |
            (F.col("loan_amount") <= 0)
        ),
        "Invalid loan amounts"
    )

    # 4. Payment validation
    assert_empty(
        payments.filter(
            F.col("payment_id").isNull() |
            F.col("loan_id").isNull() |
            F.col("payment_amount").isNull() |
            (F.col("payment_amount") < 0)
        ),
        "Invalid payment records"
    )

    assert_empty(
        payments.groupBy("payment_id")
        .count().filter(F.col("count") > 1),
        "Duplicate payment IDs"
    )

    # 5. Referential integrity: loans to customers
    orphan_loans = (
        loans.select("customer_id").distinct()
        .join(
            customers.select("customer_id").distinct(),
            "customer_id",
            "left_anti"
        )
    )

    assert_empty(
        orphan_loans,
        "Loans referencing missing customers"
    )

    # 6. Referential integrity: payments to loans
    orphan_payments = (
        payments.select("loan_id").distinct()
        .join(
            loans.select("loan_id").distinct(),
            "loan_id",
            "left_anti"
        )
    )

    assert_empty(
        orphan_payments,
        "Payments referencing missing loans"
    )

    # 7. SCD Type 2 validation
    assert_empty(
        scd.groupBy("customer_id")
        .agg(
            F.sum(
                F.col("is_current").cast("int")
            ).alias("current_count")
        )
        .filter(F.col("current_count") > 1),
        "Multiple current SCD records per customer"
    )

    assert_empty(
        scd.filter(
            F.col("effective_to").isNotNull() &
            (F.col("effective_to") < F.col("effective_from"))
        ),
        "Invalid SCD effective dates"
    )

    # 8. Gold and Silver payment reconciliation
    silver_total = (
        payments
        .filter(F.col("payment_status") == "SUCCESS")
        .agg(F.sum("payment_amount").alias("total"))
        .first()["total"]
    ) or 0

    gold_total = (
        gold.agg(F.sum("total_paid").alias("total"))
        .first()["total"]
    ) or 0

    if abs(float(silver_total) - float(gold_total)) > 0.01:
        raise AssertionError(
            f"Payment reconciliation failed: "
            f"Silver={silver_total}, Gold={gold_total}"
        )

    print("PASSED: Silver-to-Gold payment reconciliation")

    print("=" * 60)
    print("ALL DATA QUALITY TESTS PASSED")
    print("=" * 60)


# Execute inside Databricks after the main pipeline.
# run_data_quality_tests(spark)
