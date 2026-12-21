import pandas as pd
import pandas_gbq
import os
import glob 
import config


files=glob.glob(os.path.join(config.csv_file,'*.csv'))
project_id=config.project_id
dataset_name=config.dataset_name

for file in files:
    y=pd.read_csv(file)
    y.columns=y.columns.str.replace(r'[\.\s\(\)]+','_', regex=True).str.strip('_')

    file_name=os.path.basename(file).replace('.csv','')
    new_name=f'extracted_{file_name}'

    full_path=f'{dataset_name}.{new_name}'

    pandas_gbq.to_gbq(
        y,
        project_id=project_id,
        destination_table=full_path,
        if_exists='replace'
        

    )

