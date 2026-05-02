CALL load_sales_csv('/mock_data/MOCK_DATA1.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA2.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA3.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA4.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA5.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA6.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA7.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA8.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA9.csv');
CALL load_sales_csv('/mock_data/MOCK_DATA10.csv');

SELECT reindex_sale_keys(1000);

CALL load_dim_location();
CALL load_dim_customer_pet();
CALL load_dim_product_category();
CALL load_dim_product_brand();
CALL load_dim_product_material();
CALL load_dim_product_color();
CALL load_dim_product_size();
CALL load_dim_pet_category();

CALL load_dim_customer();
CALL load_dim_seller();
CALL load_dim_supplier();
CALL load_dim_store();
CALL load_dim_product();

CALL load_fact_sale();
