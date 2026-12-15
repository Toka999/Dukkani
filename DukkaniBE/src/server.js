import 'dotenv/config';
import pool from "./config/db.js";
import express from "express";


const app=express();
app.use(express.json());


async function DB_connection(){
   try{ 
    await pool.query('SELECT 1');
    console.log('✅ PostgreSQL Database connected successfully!');
    }catch(error){
        console.error('❌ Database connection failed:', error.message);
    }
};

await DB_connection();

app.listen(process.env.SERVER_PORT || 3000,()=>{
    console.log (`Express is listening on port ${process.env.SERVER_PORT||3000}`)
})