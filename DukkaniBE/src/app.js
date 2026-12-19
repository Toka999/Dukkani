import express  from "express"
import router from "./routes/index.js";

const app=express();

app.use(express.json());
app.use("/dukkaniApi",router);

export default app;