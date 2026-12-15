import pg from "pg";
import env from "./env.js";

const {Pool}=pg;

const pool=new Pool({
    user:env.DB_USER,
    host:env.DB_HOST,
    database:env.DB_NAME,
    password:env.DB_PASSWORD,
    port:env.DB_PORT
});

pool.on('error',(err)=>{
    console.error('Unexpected error on idle PostgreSQL client:',err);
    process.exit(-1);
});

export default pool;
