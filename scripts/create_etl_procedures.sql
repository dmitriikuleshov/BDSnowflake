CREATE PROCEDURE load_sales_csv(IN p_csv_file_path TEXT)
    LANGUAGE plpgsql
AS
$$
BEGIN
    EXECUTE format($copy$
        COPY staging_sales (
            external_id,
            customer_first_name,
            customer_last_name,
            customer_age,
            customer_email,
            customer_country,
            customer_postal_code,
            customer_pet_type,
            customer_pet_name,
            customer_pet_breed,
            seller_first_name,
            seller_last_name,
            seller_email,
            seller_country,
            seller_postal_code,
            product_name,
            product_category,
            product_price,
            product_quantity,
            sale_date,
            sale_customer_id,
            sale_seller_id,
            sale_product_id,
            sale_quantity,
            sale_total_price,
            store_name,
            store_location,
            store_city,
            store_state,
            store_country,
            store_phone,
            store_email,
            pet_category,
            product_weight,
            product_color,
            product_size,
            product_brand,
            product_material,
            product_description,
            product_rating,
            product_reviews,
            product_release_date,
            product_expiry_date,
            supplier_name,
            supplier_contact,
            supplier_email,
            supplier_phone,
            supplier_address,
            supplier_city,
            supplier_country
        )
        FROM %L
        WITH (
            FORMAT CSV,
            HEADER TRUE,
            DELIMITER ',',
            NULL ''
        )
    $copy$, p_csv_file_path);
END;
$$;

CREATE PROCEDURE load_dim_location()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_location
        (country, city, state, postal_code, address, location_name)
    SELECT DISTINCT
           location_source.country,
           location_source.city,
           location_source.state,
           location_source.postal_code,
           location_source.address,
           location_source.location_name
    FROM (
        SELECT md.customer_country     AS country,
               NULL::TEXT              AS city,
               NULL::TEXT              AS state,
               md.customer_postal_code AS postal_code,
               NULL::TEXT              AS address,
               NULL::TEXT              AS location_name
        FROM staging_sales AS md

        UNION

        SELECT md.seller_country,
               NULL::TEXT,
               NULL::TEXT,
               md.seller_postal_code,
               NULL::TEXT,
               NULL::TEXT
        FROM staging_sales AS md

        UNION

        SELECT md.store_country,
               md.store_city,
               md.store_state,
               NULL::TEXT,
               NULL::TEXT,
               md.store_location
        FROM staging_sales AS md

        UNION

        SELECT md.supplier_country,
               md.supplier_city,
               NULL::TEXT,
               NULL::TEXT,
               md.supplier_address,
               NULL::TEXT
        FROM staging_sales AS md
    ) AS location_source;
END;
$$;

CREATE PROCEDURE load_dim_customer_pet()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_customer_pet
        (id, name, breed, type)
    SELECT DISTINCT
           md.customer_pet_inner_id,
           md.customer_pet_name,
           md.customer_pet_breed,
           md.customer_pet_type
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_customer()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_customer
        (first_name, last_name, email, age, pet_id, location_id)
    SELECT md.customer_first_name,
           md.customer_last_name,
           md.customer_email,
           md.customer_age,
           md.customer_pet_inner_id,
           dl.id
    FROM staging_sales AS md
    JOIN dim_location AS dl
      ON dl.country = md.customer_country
     AND dl.city IS NULL
     AND dl.state IS NULL
     AND dl.postal_code IS NOT DISTINCT FROM md.customer_postal_code
     AND dl.address IS NULL
     AND dl.location_name IS NULL;
END;
$$;

CREATE PROCEDURE load_dim_seller()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_seller
        (first_name, last_name, email, location_id)
    SELECT md.seller_first_name,
           md.seller_last_name,
           md.seller_email,
           dl.id
    FROM staging_sales AS md
    JOIN dim_location AS dl
      ON dl.country = md.seller_country
     AND dl.city IS NULL
     AND dl.state IS NULL
     AND dl.postal_code IS NOT DISTINCT FROM md.seller_postal_code
     AND dl.address IS NULL
     AND dl.location_name IS NULL;
END;
$$;

CREATE PROCEDURE load_dim_supplier()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_supplier
        (id, name, contact, email, phone, location_id)
    SELECT md.supplier_inner_id,
           md.supplier_name,
           md.supplier_contact,
           md.supplier_email,
           md.supplier_phone,
           dl.id
    FROM staging_sales AS md
    JOIN dim_location AS dl
      ON dl.country = md.supplier_country
     AND dl.city IS NOT DISTINCT FROM md.supplier_city
     AND dl.state IS NULL
     AND dl.postal_code IS NULL
     AND dl.address IS NOT DISTINCT FROM md.supplier_address
     AND dl.location_name IS NULL;
END;
$$;

CREATE PROCEDURE load_dim_product_category()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product_category
        (name)
    SELECT DISTINCT md.product_category
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_product_brand()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product_brand
        (name)
    SELECT DISTINCT md.product_brand
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_product_material()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product_material
        (name)
    SELECT DISTINCT md.product_material
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_product_color()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product_color
        (name)
    SELECT DISTINCT md.product_color
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_product_size()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product_size
        (name)
    SELECT DISTINCT md.product_size
    FROM staging_sales AS md;
END;
$$;

CREATE PROCEDURE load_dim_pet_category()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_pet_category
        (name)
    SELECT DISTINCT md.pet_category
    FROM staging_sales AS md;
END;
$$;

CREATE FUNCTION reindex_sale_keys(IN p_batch_size INTEGER)
    RETURNS VOID
    LANGUAGE plpgsql
AS
$$
BEGIN
    UPDATE staging_sales
    SET sale_customer_id = sale_customer_id + ((id - 1) / p_batch_size) * p_batch_size,
        sale_seller_id   = sale_seller_id + ((id - 1) / p_batch_size) * p_batch_size,
        sale_product_id  = sale_product_id + ((id - 1) / p_batch_size) * p_batch_size;
END;
$$;

CREATE PROCEDURE load_dim_store()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_store
        (id, email, name, phone, location_id)
    SELECT md.store_inner_id,
           md.store_email,
           md.store_name,
           md.store_phone,
           dl.id
    FROM staging_sales AS md
    JOIN dim_location AS dl
      ON dl.country = md.store_country
     AND dl.city IS NOT DISTINCT FROM md.store_city
     AND dl.state IS NOT DISTINCT FROM md.store_state
     AND dl.postal_code IS NULL
     AND dl.address IS NULL
     AND dl.location_name IS NOT DISTINCT FROM md.store_location;
END;
$$;

CREATE PROCEDURE load_dim_product()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO dim_product
        (
            id,
            name,
            description,
            price,
            quantity,
            weight,
            rating,
            reviews,
            release_date,
            expiry_date,
            category_id,
            brand_id,
            material_id,
            color_id,
            size_id
        )
    SELECT md.product_inner_id,
           md.product_name,
           md.product_description,
           md.product_price,
           md.product_quantity,
           md.product_weight,
           md.product_rating,
           md.product_reviews,
           md.product_release_date,
           md.product_expiry_date,
           dpc.id,
           dpb.id,
           dpm.id,
           dpco.id,
           dps.id
    FROM staging_sales AS md
    JOIN dim_product_category AS dpc
      ON dpc.name = md.product_category
    JOIN dim_product_brand AS dpb
      ON dpb.name = md.product_brand
    JOIN dim_product_material AS dpm
      ON dpm.name = md.product_material
    JOIN dim_product_color AS dpco
      ON dpco.name = md.product_color
    JOIN dim_product_size AS dps
      ON dps.name = md.product_size;
END;
$$;

CREATE PROCEDURE load_fact_sale()
    LANGUAGE plpgsql
AS
$$
BEGIN
    INSERT INTO fact_sale
        (
            customer_id,
            date,
            product_id,
            quantity,
            seller_id,
            store_id,
            total_price,
            pet_category_id,
            supplier_id
        )
    SELECT md.sale_customer_id,
           md.sale_date,
           md.sale_product_id,
           md.sale_quantity,
           md.sale_seller_id,
           md.store_inner_id,
           md.sale_total_price,
           dpc.id,
           md.supplier_inner_id
    FROM staging_sales AS md
    JOIN dim_pet_category AS dpc
      ON dpc.name = md.pet_category;
END;
$$;
