import { PayOS } from "@payos/node";
import axios from "axios";
import crypto from "crypto";
import dotenv from "dotenv";

dotenv.config();
// const PAYOS_CLIENT_ID = process.env.PAYOS_CLIENT_ID;
// const PAYOS_API_KEY = process.env.PAYOS_API_KEY;
// const PAYOS_CHECKSUM_KEY = process.env.PAYOS_CHECKSUM_KEY;
// console.log("PAYOS_CHECKSUM_KEY:", PAYOS_CHECKSUM_KEY); // Debug
// const payos = axios.create({
//   baseURL: "https://api-merchant.payos.vn", // base URL đúng
//   headers: {
//     "x-client-id": PAYOS_CLIENT_ID,
//     "x-api-key": PAYOS_API_KEY,
//     "Content-Type": "application/json",
//   },
// });

dotenv.config();

const payos = new PayOS(
  process.env.PAYOS_CLIENT_ID,
  process.env.PAYOS_API_KEY,
  process.env.PAYOS_CHECKSUM_KEY
);

export default payos;
