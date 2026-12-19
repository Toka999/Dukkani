import {Router} from "express";
import {userRegister} from "./auth.controller.js";
const router=Router();



router.post("/register",userRegister);
//router.post("/login");
//router.get("/google");

//router.post("/logout");

export default router;