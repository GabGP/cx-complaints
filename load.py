import pandas as pd
import os

from dotenv import load_dotenv
from sqlalchemy import create_engine, URL

load_dotenv()

# Connecting to the database
url = URL.create(
    "mssql+mssqlpython", 
    username="sa",
    password=os.environ["DB_PASSWORD"],
    host="localhost",
    port=1433,
    database="Complaints",
    query={"TrustServerCertificate": "yes"}
)
engine = create_engine(url)

# Extracting the csv data as dataframe with pandas
df = pd.read_csv("./data/Financial Consumer Complaints.csv",
                 dtype=str,
                 keep_default_na=False)

# print(df.head)

# Loading the raw data into the database
df.to_sql(
        name="complaints",
        con=engine.connect(),
        schema="raw",
        if_exists="replace",
        index=False
    )