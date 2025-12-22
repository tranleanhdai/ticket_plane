import express from "express";
import DetailBooking from "../models/detail_booking.model.js";
import Booking from "../models/booking.model.js";
import Seat from "../models/seat.model.js";

const router = express.Router();

// Lấy tất cả detail_booking
router.get("/", async (req, res) => {
  try {
    const details = await DetailBooking.findAll({
      include: [Booking, Seat]
    });
    res.json(details);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Lấy detail_booking theo booking_id
router.get("/:booking_id", async (req, res) => {
  try {
    const details = await DetailBooking.findAll({
      where: { booking_id: req.params.booking_id },
      include: [Seat]
    });
    res.json(details);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Thêm chi tiết booking
router.post("/", async (req, res) => {
  try {
    const detail = await DetailBooking.create(req.body);
    res.status(201).json(detail);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Cập nhật (vd: đổi seat hoặc giá)
router.put("/:booking_id/:seat_id", async (req, res) => {
  try {
    const { booking_id, seat_id } = req.params;
    const detail = await DetailBooking.findOne({ where: { booking_id, seat_id } });

    if (!detail) return res.status(404).json({ error: "Detail not found" });

    await detail.update(req.body);
    res.json(detail);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Xóa chi tiết booking
router.delete("/:booking_id/:seat_id", async (req, res) => {
  try {
    const { booking_id, seat_id } = req.params;
    const detail = await DetailBooking.findOne({ where: { booking_id, seat_id } });

    if (!detail) return res.status(404).json({ error: "Detail not found" });

    await detail.destroy();
    res.json({ message: "Detail booking deleted" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

export default router;
