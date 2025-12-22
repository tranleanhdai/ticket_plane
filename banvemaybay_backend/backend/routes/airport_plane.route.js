import express from 'express';
import Air from '../models/air.model.js';
import AirportPlane from '../models/airportplane.model.js';
import Seat from '../models/seat.model.js';
import Brand from '../models/brand.model.js';
import SeatAir from '../models/seat_air.model.js';
import { Op,Sequelize } from "sequelize";
import sequelize from '../config/db.js';

const router = express.Router();
router.get("/:id", async (req, res) => {
  try {
    const airportId = req.params.id;
    const airportPlanes = await AirportPlane.findAll({
      where: { airport_id: airportId,quantity: { [Op.gte]: 1 } },
      include: [
        {
          model: Air,
          attributes: ["id", "name", "capacity"],
          include: [{ model: Brand, attributes: ["id", "name"] }]
        }
      ],
      attributes: {
        include: [
          [
            Sequelize.literal(`(
              SELECT COUNT(*) FROM seat s 
              JOIN seat_air AS sa ON s.seat_id = sa.id
              WHERE s.airport_plane_id = AirportPlane.id 
              AND sa.class = 0
            )`),
            "economySeats"
          ],
          [
            Sequelize.literal(`(
              SELECT COUNT(*) FROM seat s 
              JOIN seat_air AS sa ON s.seat_id = sa.id
              WHERE s.airport_plane_id = AirportPlane.id 
              AND sa.class = 1
            )`),
            "businessSeats"
          ]
        ]
      }
    });

    res.json(airportPlanes);
  } catch (error) {
    console.error("Error fetching airport planes:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});

//Add
router.post("/", async (req, res) => {
  try {
    const {
      airportId,
      name,
      capacity,
      brandId,
      economySeats,
      businessSeats,
      economyPrice,
      businessPrice,
    } = req.body;

    // 1️⃣ TÌM ID TRỐNG CHO AIR (Máy bay)
    const airCount = await Air.count();
    let airId = null;
    for (let i = 1; i <= airCount + 100; i++) {
      const exists = await Air.findByPk(i.toString());
      if (!exists) {
        airId = i.toString();
        break;
      }
    }

    // 2️⃣ TÌM ID TRỐNG CHO AIRPORT_PLANE
    const apCount = await AirportPlane.count();
    let airPortPlaneId = null;
    for (let i = 1; i <= apCount + 100; i++) {
      const exists = await AirportPlane.findByPk(i.toString());
      if (!exists) {
        airPortPlaneId = i.toString();
        break;
      }
    }

    // 3️⃣ TẠO AIR VÀ AIRPORT_PLANE
    const newAir = await Air.create({
      id: airId,
      name,
      capacity,
      brand_id: brandId,
    });

    const newAirportPlane = await AirportPlane.create({
      id: airPortPlaneId,
      airport_id: airportId,
      air_id: newAir.id,
      quantities: economySeats + businessSeats,
    });

    // 4️⃣ XỬ LÝ GHẾ (Tìm ID trống cho từng ghế để tránh trùng lặp tuyệt đối)
    
    // Hàm tìm ID ghế trống tiếp theo (bắt đầu tìm từ startFrom)
    const findNextSeatId = async (startFrom) => {
      let id = startFrom;
      while (true) {
        // Kiểm tra xem ID này có tồn tại trong SeatAir chưa
        const exists = await SeatAir.findByPk(id);
        if (!exists) return id;
        id++;
      }
    };

    // Lấy max ID hiện tại để làm mốc tìm kiếm cho nhanh
    let currentSeatIdScan = (await SeatAir.max('id')) || 0;
    currentSeatIdScan++; 

    // 💺 Ghế hạng thường
    for (let i = 0; i < economySeats; i++) {
      // Tìm ID trống chắc chắn
      const validSeatId = await findNextSeatId(currentSeatIdScan);
      
      await SeatAir.create({
        id: validSeatId,
        air_id: newAir.id,
        class: 0,
        status: 0,
        price: economyPrice || 100,
      });
      await Seat.create({
        airport_plane_id: airPortPlaneId,
        seat_id: validSeatId,
        status: 0,
      });
      
      // Cập nhật mốc tìm kiếm cho vòng lặp sau
      currentSeatIdScan = validSeatId + 1;
    }

    // 💺 Ghế hạng thương gia
    for (let i = 0; i < businessSeats; i++) {
      const validSeatId = await findNextSeatId(currentSeatIdScan);

      await SeatAir.create({
        id: validSeatId,
        air_id: newAir.id,
        class: 1,
        status: 0,
        price: businessPrice || 200,
      });
      await Seat.create({
        airport_plane_id: airPortPlaneId,
        seat_id: validSeatId,
        status: 0,
      });
      
      currentSeatIdScan = validSeatId + 1;
    }

    res.status(201).json(newAirportPlane);
  } catch (error) {
    console.error("Error creating airport plane:", error);
    res.status(500).json({ error: "Internal server error: " + error.message });
  }
});

// POST: Add existing air to airport (Chỉ tạo AirportPlane và Seat)
router.post("/existing", async (req, res) => {
    try {
        let { airId, airportId } = req.body; // Cần lấy airId và airportId

        // 1️⃣ Lấy thông tin Air và các SeatAir mẫu
        const air = await Air.findByPk(airId);
        if (!air) return res.status(404).json({message: "Máy bay không tồn tại"});

        const seatAirs = await SeatAir.findAll({
          where: { air_id: airId },
          attributes: ["id", "class", "status", "price"],
        });

        const economySeats = seatAirs.filter(s => s.class === 0).length;
        const businessSeats = seatAirs.filter(s => s.class === 1).length;

        // 2️⃣ TÌM ID TRỐNG CHO AIRPORT_PLANE (Logic Customer)
        const apCount = await AirportPlane.count();
        let airPortPlaneId = null;
        for (let i = 1; i <= apCount + 100; i++) {
            const exists = await AirportPlane.findByPk(i.toString());
            if (!exists) {
                airPortPlaneId = i.toString();
                break;
            }
        }

        // 3️⃣ Tạo AirportPlane
        const newAirportPlane = await AirportPlane.create({ 
            id: airPortPlaneId, 
            airport_id: airportId, 
            air_id: air.id, 
            quantities: economySeats + businessSeats 
        });

        // 4️⃣ Tạo Seat (tham chiếu đến SeatAir cũ)
        // Lưu ý: SeatAir đã có ID cố định gắn với loại máy bay, nên ở đây chỉ tạo Seat
        for (const seatAir of seatAirs) {
          await Seat.create({
            airport_plane_id: newAirportPlane.id,
            seat_id: seatAir.id, // 🔥 Tham chiếu ID ghế mẫu
            status: 0,
          });
        }

        res.status(201).json(newAirportPlane);
    } catch (error) {
        console.error("Error creating existing airport plane:", error);
        res.status(500).json({ error: "Internal server error: " + error.message });
    }
});

// //update
// router.put("/:id", async (req, res) => {
//   try {
//     const airportPlaneId = req.params.id;
//     const { name, capacity, brandId } = req.body;

//     // Lấy airport_plane + air
//     const airportPlane = await AirportPlane.findByPk(airportPlaneId);
//     if (!airportPlane) {
//       return res.status(404).json({ error: "AirportPlane not found" });
//     }

//     const air = await Air.findByPk(airportPlane.air_id);
//     if (!air) {
//       return res.status(404).json({ error: "Air not found" });
//     }

//     // Cập nhật Air
//     air.name = name || air.name;
//     air.capacity = capacity || air.capacity;
//     air.brand_id = brandId || air.brand_id;
//     await air.save();

//     // Nếu có quantity thì update AirportPlane
//     if (req.body.quantity) {
//       airportPlane.quantity = req.body.quantity;
//       await airportPlane.save();
//     }

//     res.json({ message: "✅ Updated successfully", airportPlane, air });
//   } catch (error) {
//     console.error("Error updating airport plane:", error);
//     res.status(500).json({ error: "Internal server error" });
//   }
// });


//delete
router.delete("/:id", async (req, res) => {
  // 1. Bắt đầu một Transaction
  const t = await sequelize.transaction();
  
  try {
    const airportPlaneId = req.params.id;
    const airportPlane = await AirportPlane.findByPk(airportPlaneId);
    
    if (!airportPlane) {
      await t.rollback(); // Hủy giao dịch nếu không tìm thấy
      return res.status(404).json({ message: "Không tìm thấy máy bay" });
    }

    // 2. Xóa ghế (Kèm theo transaction t)
    // Dữ liệu chưa mất thật, chỉ đang trong trạng thái chờ
    await Seat.destroy({ 
      where: { airport_plane_id: airportPlaneId },
      transaction: t 
    });

    // 3. Xóa máy bay (Kèm theo transaction t)
    // Nếu dòng này lỗi (do dính khóa ngoại Flight...), nó sẽ nhảy xuống catch
    await AirportPlane.destroy({ 
      where: { id: airportPlaneId },
      transaction: t 
    });

    // 4. Nếu mọi thứ trót lọt, xác nhận xóa thật sự
    await t.commit(); 
    res.json({ message: "🗑️ Xóa thành công" });

  } catch (error) {
    // 5. Nếu có bất kỳ lỗi nào, HOÀN TÁC MỌI THỨ (Rollback)
    // Ghế sẽ được khôi phục lại như chưa từng bị xóa
    await t.rollback(); 
    
    console.error("Error deleting airport plane:", error);

    // Bắt lỗi ràng buộc khóa ngoại (ví dụ: máy bay đang có chuyến bay)
    if (error.name === 'SequelizeForeignKeyConstraintError') {
      return res.status(400).json({ 
        message: "Không thể xóa: Máy bay này đang được xếp lịch bay hoặc đã có vé bán!" 
      });
    }

    res.status(500).json({ error: "Lỗi hệ thống: " + error.message });
  }
});

router.get("/airport/:id", async (req, res) => {
  try {
    const airportId = req.params.id;
    const airportPlanes = await AirportPlane.findAll({
      where: { airport_id: airportId },
      include: [
        {
          model: Air,
          attributes: ["id", "name", "capacity"],
          include: [{ model: Brand, attributes: ["id", "name"] }]
        }
      ],
      attributes: {
        include: [
          [
            Sequelize.literal(`(
              SELECT COUNT(*) FROM seat s 
              JOIN seat_air AS sa ON s.seat_id = sa.id
              WHERE s.airport_plane_id = AirportPlane.id 
              AND sa.class = 0
            )`),
            "economySeats"
          ],
          [
            Sequelize.literal(`(
              SELECT COUNT(*) FROM seat s 
              JOIN seat_air AS sa ON s.seat_id = sa.id
              WHERE s.airport_plane_id = AirportPlane.id 
              AND sa.class = 1
            )`),
            "businessSeats"
          ]
        ]
      }
    });

    res.json(airportPlanes);
  } catch (error) {
    console.error("Error fetching airport planes:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});
export default router;