FROM python:3.12-slim
RUN pip install --no-cache-dir dbt-core==1.10.23 dbt-postgres==1.10.2
WORKDIR /usr/app
ENTRYPOINT ["dbt"]
