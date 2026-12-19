/*Update database  for products pictures upload and OAuth2.0 enabling */

ALTER TABLE stores
    ADD COLUMN drive_folder_url TEXT,
    ADD COLUMN google_id VARCHAR(255) UNIQUE,
    ALTER COLUMN owner_password DROP NOT NULL;



ALTER TABLE stores
  ADD CONSTRAINT chk_drive_folder_url
  CHECK (
     drive_folder_url IS NULL OR
     drive_folder_url ~ '^https:\/\/drive\.google\.com\/drive\/(u\/\d+\/)?folders\/[a-zA-Z0-9_-]+(\?.*)?$'
  );



ALTER TABLE stores
  ADD CONSTRAINT chk_auth_method
  CHECK (
     (google_id IS NOT NULL) OR
     (owner_password IS NOT NULL AND LENGTH(owner_password)>=60);
  );



ALTER TABLE products
    ADD COLUMN img_url TEXT;



ALTER TABLE products
    ADD CONSTRAINT check_product_img_url 
    CHECK(
     img_url IS NULL OR
     img_url ~ '^https:\/\/(drive\.google\.com\/(file\/d\/|uc\?.*id=|open\?id=)|lh3\.googleusercontent\.com\/d\/)[a-zA-Z0-9_-]+'
    );
