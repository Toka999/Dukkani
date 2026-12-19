import env from "../config/env.js";

export class AppError extends Error{
    constructor(statusCode ,message){
        super(message);
        this.statusCode=statusCode;
        this.isOperational=true;
    }
}

export function globalErrorHandler(err,req,res,next){
    const statusCode=err.statusCode ||500;
    const message=err.isOperational?err.message:"unexpected internal server error! ";
   
    console.log((env.ENV==="dev"&&{stack:err.stack}));
    return res.status(statusCode).json({
        success:false,
        message
    });
};