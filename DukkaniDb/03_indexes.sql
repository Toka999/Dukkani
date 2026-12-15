/*
    GIN "generalized inverted index" indexing--> for text or "arrays , json" searching in chat notes 
    for sub text searching or misstypo but still gets the intended word we use the "pg_trgm" extension on the level of the database 
*/
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_orders_chat_notes_trgm ON orders USING GIN (chat_notes gin_trgm_ops);


/*
    BRIN INDEXING --> FOR searching in time stamps for dates and hours 
*/