import 'dotenv/config';
import pool from "./config/db.js";
import app from "./app.js";
import { globalErrorHandler } from './middlewares/errorHandler.js';



async function DB_connection(){
   try{ 
    await pool.query('SELECT 1');
    console.log('✅ PostgreSQL Database connected successfully!');
    }catch(error){
        console.error('❌ Database connection failed:', error.message);
    }
};
await DB_connection();


app.use(globalErrorHandler);
app.listen(process.env.SERVER_PORT || 3000,()=>{
  try { 
    console.log (`✅ Express is listening on port ${process.env.SERVER_PORT||3000}`);
    }catch(error){
        console.log (`❌ Express is not listening ${error}`);
    }
});