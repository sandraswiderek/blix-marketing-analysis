from google.cloud import bigquery

PROJECT_ID = "blix-marketing-analysis"

client = bigquery.Client(project=PROJECT_ID, location="EU")

schemas = {
    "installs": [
        ("install_id", "STRING"),
        ("device_key", "STRING"),
        ("ad_id", "STRING"),
        ("install_time", "INTEGER"),
        ("channel", "STRING"),
        ("campaign", "STRING")
    ],
    "events": [
        ("user_ref", "STRING"),
        ("event_time", "INTEGER"),
        ("event_name", "STRING"),
        ("system", "STRING"),
        ("app_version", "STRING")
    ],
    "ad_network_downloads": [
        ("network", "STRING"),
        ("campaign_name", "STRING"),
        ("advertising_id", "STRING"),
        ("reported_at", "INTEGER")
    ],
    "spend": [
        ("day", "DATE"),
        ("channel", "STRING"),
        ("campaign", "STRING"),
        ("cost_pln", "NUMERIC")
    ]
}

for table_name, columns in schemas.items():
    table_id = f"{PROJECT_ID}.raw.{table_name}"

    job_config = bigquery.LoadJobConfig(
        schema=[
            bigquery.SchemaField(name, data_type)
            for name, data_type in columns
        ],
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        write_disposition="WRITE_TRUNCATE"
    )

    with open(f"data/{table_name}.csv", "rb") as file:
        job = client.load_table_from_file(
            file, table_id, job_config=job_config
        )

    job.result()
    print(f"{table_name}: {job.output_rows} rows loaded")