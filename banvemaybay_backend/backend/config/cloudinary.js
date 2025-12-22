import { v2 as cloudinary } from "cloudinary";

cloudinary.config({
  cloud_name: "dcucspcvz",      // Cloud name của bạn
  api_key: "311382616762753",  // API key
  api_secret: "p9zhRDizwWyTNVDvy-JzEMu-pDI", // API secret
});

export default cloudinary;
