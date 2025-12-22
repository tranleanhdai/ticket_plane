import express from "express";
import Air from "../models/air.model.js";
import Brand from "../models/brand.model.js";
import Seat from "../models/seat.model.js";
import SeatAir from "../models/seat_air.model.js";
import AirportPlane from "../models/airportplane.model.js";
import { Sequelize } from "sequelize";
import sequelize from "../config/db.js";

const router = express.Router();
// GET all air
router.get("/list", async (req, res) => {
  try {
    const air = await Air.findAll({
      include: [{ model: Brand }],
      attributes: {
        include: [
          // Đếm số ghế economy
          [
            Sequelize.literal(`(
              SELECT COUNT(*)
              FROM seat_air AS s
              WHERE s.air_id = Air.id AND s.class = 0
            )`),
            'economySeats'
          ],
          // Đếm số ghế business
          [
            Sequelize.literal(`(
              SELECT COUNT(*)
              FROM seat_air AS s
              WHERE s.air_id = Air.id AND s.class = 1
            )`),
            'businessSeats'
          ]
        ]
      }
    });

    res.json(air);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// POST create air
router.post("/add", async (req, res) => {
  try {
    const {
      name,
      capacity,
      brandId,
      economySeats,
      businessSeats,
      economyPrice,     // 💰 nhận thêm giá vé hạng thường
      businessPrice,    // 💰 nhận thêm giá vé thương gia
    } = req.body;

    const aircount = await Air.count();
    let airId = null;
    let seatId = null;

    // 🔹 Tìm ID trống cho Air
    for (let i = 0; i <= aircount + 1; i++) {
      if (await Air.findByPk(i.toString()) == null) {
        airId = i.toString();
        break;
      }
    }

    // 🔹 Tìm ID trống cho SeatAir
    const seatCount = await SeatAir.count();
    for (let i = 0; i <= seatCount + 1; i++) {
      if (await SeatAir.findByPk(i) === null) {
        seatId = i;
        break;
      }
    }

    // 🔹 Tạo máy bay mới
    const newAir = await Air.create({
      id: airId,
      name,
      capacity,
      brand_id: brandId,
    });

    // 🔹 Tạo ghế hạng thường
    for (let i = 0; i < economySeats; i++) {
      if (await SeatAir.findByPk(seatId) === null) {
        await SeatAir.create({
          id: seatId,
          air_id: newAir.id,
          class: 0,
          status: 0,
          price: economyPrice, // 💰 dùng giá vé từ frontend
        });
      } else {
        i--;
      }
      seatId++;
    }

    // 🔹 Tạo ghế hạng thương gia
    for (let i = 0; i < businessSeats; i++) {
      if (await SeatAir.findByPk(seatId) === null) {
        await SeatAir.create({
          id: seatId,
          air_id: newAir.id,
          class: 1,
          status: 0,
          price: businessPrice, // 💰 dùng giá vé từ frontend
        });
      } else {
        i--;
      }
      seatId++;
    }

    res.status(201).json(newAir);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});



// PUT update air
router.put("/update/:id", async (req, res) => {
  try {
    const { name, capacity, brandId, economySeats, businessSeats } = req.body;
    const air = await Air.findByPk(req.params.id);
    if (!air) return res.status(404).json({ error: "Air not found" });

    // Lấy danh sách airport-plane liên kết với air
    const listAirportPlane = await AirportPlane.findAll({
      where: { air_id: req.params.id },
    });

    // Lấy danh sách ghế hiện tại trong SeatAir
    const economySeatAirs = await SeatAir.findAll({
      where: { air_id: req.params.id, class: 0 },
      order: [["id", "DESC"]],
    });
    const businessSeatAirs = await SeatAir.findAll({
      where: { air_id: req.params.id, class: 1 },
      order: [["id", "DESC"]],
    });

    // === ECONOMY SEAT ===
    if (economySeats < economySeatAirs.length) {
      const toDelete = economySeatAirs.slice(0, economySeatAirs.length - economySeats);

      await Promise.all(
        toDelete.map(async (seatAir) => {
          await Seat.destroy({ where: { seat_id: seatAir.id } });
          await seatAir.destroy();
        })
      );
    } else if (economySeats > economySeatAirs.length) {
      let diff = economySeats - economySeatAirs.length;
      let newId = 1;

      while (diff > 0) {
        const existing = await SeatAir.findByPk(newId);
        if (!existing) {
          const newSeatAir = await SeatAir.create({
            id: newId,
            air_id: req.params.id,
            class: 0,
            status: 0,
            price: 100,
          });

          for (const ap of listAirportPlane) {
            await Seat.create({
              airport_plane_id: ap.id,
              seat_id: newSeatAir.id,
              status: 0,
            });
          }
          diff--;
        }
        newId++;
      }
    }
    // === BUSINESS SEAT ===
    if (businessSeats < businessSeatAirs.length) {
      const toDelete = businessSeatAirs.slice(0, businessSeatAirs.length - businessSeats);

      await Promise.all(
        toDelete.map(async (seatAir) => {
          await Seat.destroy({ where: { seat_id: seatAir.id } });
          await seatAir.destroy();
        })
      );
    } else if (businessSeats > businessSeatAirs.length) {
      let diff = businessSeats - businessSeatAirs.length;
      let newId = 1;

      while (diff > 0) {
        const existing = await SeatAir.findByPk(newId);
        if (!existing) {
          const newSeatAir = await SeatAir.create({
            id: newId,
            air_id: req.params.id,
            class: 1,
            status: 0,
            price: 200,
          });

          for (const ap of listAirportPlane) {
            await Seat.create({
              airport_plane_id: ap.id,
              seat_id: newSeatAir.id,
              status: 0,
            });
          }
          diff--;
        }
        newId++;
      }
    }


    // Cập nhật lại thông tin máy bay
    await air.update(req.body);
    res.json(air);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});


//DELETE delete air
router.delete("/delete/:id", async (req, res) => {
  const transaction = await sequelize.transaction(); // 🔒 đảm bảo tính toàn vẹn dữ liệu
  try {
    const airId = req.params.id;

    // 1️⃣ Kiểm tra máy bay có tồn tại không
    const air = await Air.findByPk(airId);
    if (!air) {
      await transaction.rollback();
      return res.status(404).json({ error: "Air not found" });
    }

    // 2️⃣ Lấy tất cả AirportPlane liên quan đến air
    const airportPlanes = await AirportPlane.findAll({
      where: { air_id: airId },
      transaction,
    });

    // 3️⃣ Xóa toàn bộ Seat của các AirportPlane này
    await Promise.all(
      airportPlanes.map(async (app) => {
        await Seat.destroy({
          where: { airport_plane_id: app.id },
          transaction,
        });
      })
    );

    // 4️⃣ Xóa các AirportPlane liên quan
    await AirportPlane.destroy({
      where: { air_id: airId },
      transaction,
    });

    // 5️⃣ Xóa tất cả SeatAir thuộc Air này
    await SeatAir.destroy({
      where: { air_id: airId },
      transaction,
    });

    // 6️⃣ Cuối cùng xóa Air
    await air.destroy({ transaction });

    // 7️⃣ Commit transaction
    await transaction.commit();
    res.json({ message: "✈️ Air and related data deleted successfully" });

  } catch (err) {
    await transaction.rollback();
    console.error("❌ Error deleting air:", err);
    if (err.name === 'SequelizeForeignKeyConstraintError') {
      return res.status(409).json({
        // Đây là message sẽ hiện lên Dialog bên Flutter
        message: "Không thể xóa: Loại máy bay này đang được sử dụng (đã cấu hình ghế hoặc có máy bay thực tế đang hoạt động)!"
      });
    }
    res.status(500).json({ error: err.message });
  }
});


export default router;
