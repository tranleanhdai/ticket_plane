import express from "express";
import Air from "../models/air.model.js";
import Brand from "../models/brand.model.js";
const router = express.Router();

router.get("/list", async (req, res) => {
  try {
    const brands = await Brand.findAll();
    res.json(brands);
  } catch (error) {
    console.error("Error fetching brands:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});
export default router;