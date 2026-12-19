import pool from "../../config/db.js";
import env from "../../config/env.js";




export async function addStoreToDB(storeName,ownerName,gmail,ownerPassword=null, ownerPhone){
   try{
        const queryText=`
            INSERT INTO stores (store_name, store_owner_name,email,owner_password,phone) 
            VALUES ($1,$2,$3,$4,$5) 
            RETURNING id, store_name, store_owner_name, email, phone, created_at
            `;
        const values=[storeName,ownerName,gmail,ownerPassword, ownerPhone];
        const result=await pool.query(queryText,values);
        console.log("db result",result);
        return result.rows[0];
    }catch(error){
       env.ENV==="dev"? console.log({msg:"db error", error }):console.log(1); 
       const[column,value]=error.detail.split("=");
       return {code:error.code,detail:value};
    }

}


//export async function 