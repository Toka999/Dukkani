import{addStoreToDB} from "./auth.service.js";
import crypto from "node:crypto";
import { promisify } from "node:util";
import { AppError } from "../../middlewares/errorHandler.js";

const scryptAsync=promisify(crypto.scrypt);
const keyLength=60;

async function hashPassword(password){
    const salt=crypto.randomBytes(16).toString('hex');
    const hashKey=await scryptAsync(password,salt,keyLength);
    return `${salt}:${hashKey.toString('hex')}`;
}


async function verifyPassword(password){
    const [salt,hashKey] = password.split(':');
    if (!salt || !hashKey) return false;
    const storedKeyBuffer=Buffer.from(hashKey,'hex');
    const derivedKeyBuffer=await scryptAsync(password, salt,keyLength);
    return crypto.timingSafeEqual(storedKeyBuffer,derivedKeyBuffer);

}

function nameTrimmer(name){
    return name.trim();
}

export async function userRegister (req,res,next){
    try{
        const {storeName,ownerName,gmail,ownerPassword, ownerPhone}=req.body;
        const ownersPassword=await hashPassword(ownerPassword);
        const storeNames=nameTrimmer(storeName);
        const ownerNames=nameTrimmer(ownerName);
        if(!storeNames|| !ownerNames) return next(new AppError(400, "owner name or store name cannot be empty" ));
        const result=await addStoreToDB(storeNames,ownerNames,gmail,ownersPassword, ownerPhone);
        if(!result||result===null) return next(new AppError(400,"client data input error"));
        if(result.code==='23505') {
            const value=result.detail;
            return next(new AppError(400,`value ${value} `));
        }
        return res.status(201).json({message:"registration succeeded",user:result});
    }catch(error){
        next(error);
    }
}