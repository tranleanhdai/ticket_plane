import express from "express";
import Flight from "../models/flight.model.js";
import AirportPlane from "../models/airportplane.model.js";
import { authMiddleware } from "../middleware/auth.js";
import jwt from "jsonwebtoken";
import Staff from "../models/staff.model.js";
import Airport from "../models/airport.model.js";
import Air from "../models/air.model.js";
import City from "../models/city.model.js";
import { Op, fn, col, where, literal, Sequelize } from "sequelize";
import dayjs from "dayjs";
import Seat from "../models/seat.model.js";
import SeatAir from "../models/seat_air.model.js";

const router = express.Router();

const JWT_SECRET = "banvemaybay-secret";
//GET all flight
// GET all flights by staff's airport
router.get("/list-staff", authMiddleware, async (req, res) => {
  try {
    const header = req.headers["authorization"];
    if (!header) return res.status(401).json({ error: "Thiếu token xác thực" });
    const token = header.split(" ")[1];
    const decoded = jwt.verify(token, JWT_SECRET);
    const userId = decoded.id;
    // Lấy thông tin staff
    const staff = await Staff.findOne({ where: { customer_id: userId } });
    if (!staff) {
      return res.status(404).json({ error: "Không tìm thấy nhân viên" });
    }
    // Lấy danh sách chuyến bay theo sân bay làm việc
    const flights = await Flight.findAll({
      where: { start_airport_id: staff.airport_id },
      include: [
        {
          model: Airport,
          as: "startAirport",
          attributes: ["id", "name"],
        },
        {
          model: Airport,
          as: "endAirport",
          attributes: ["id", "name"],
        },
        {
          model: AirportPlane,
          as: "airportPlane",
          attributes: ["id"],
          include: [{ model: Air, attributes: ["id", "name"] }],
        },
      ],
      order: [["time_flight", "ASC"]],
    });

    res.status(200).json(flights);
  } catch (error) {
    console.error("Error fetching flights:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});


//GET flight follow airport
router.get("/list/:airportId", authMiddleware, async (req, res) => {
  try {
    const airport_id = req.params;
    const flights = await Flight.findAll({ where: { start_airport_id: airport_id } });
    res.json(flights);
  } catch (error) {
    console.error("Error fetching flights:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});

// POST /add - create flight
router.post("/add", async (req, res) => {
  try {
    const {
      time_flight,
      air_id,
      start_airport_id,
      end_airport_id,
    } = req.body;
    console.log("Thời gian bay : ", time_flight);
    const date = new Date(time_flight);
    // Chuyển từ UTC sang +7 (VN)
    date.setHours(date.getHours() + 7);
    var time_flight_converted = time_flight;
    // Nếu người dùng gửi dạng ISO, ta convert lại
    if (time_flight.includes("T")) {
      const date = new Date(time_flight);
      time_flight_converted = `${date.getFullYear()}-${String(
        date.getMonth() + 1
      ).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")} ${String(
        date.getHours()
      ).padStart(2, "0")}:${String(date.getMinutes()).padStart(2, "0")}:${String(
        date.getSeconds()
      ).padStart(2, "0")}`;
    }
    // Kiểm tra các trường bắt buộc
    if (
      !date ||
      !air_id ||
      !start_airport_id ||
      !end_airport_id
    ) {
      return res.status(400).json({ error: "Thiếu dữ liệu bắt buộc" });
    }
    console.log("tới đây");
    var id = (await Flight.count()) + 1;
    for (let i = 1; i <= id; i++) {
      var existingFlight = await Flight.findByPk(i.toString());
      if (!existingFlight) {
        id = i;
        break;
      }
    }
    // Tạo flight mới
    const flight = await Flight.create({
      id: id.toString(),
      time_flight: date,
      price: 1,
      status:0,
      air_id,
      start_airport_id,
      end_airport_id,
    });
    await AirportPlane.update(
      { quantity: Sequelize.literal('quantity - 1') },
      { where: { id: air_id } }
    );

    res.status(201).json(flight);
  } catch (error) {
    console.error("Error creating flight:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});

// PUT : update flight
router.put("/update/:flightId", async (req, res) => {
  try {
    const {
      time_flight,
      price,
      status,
      air_id,
      end_airport_id,
    } = req.body;

    const { flightId } = req.params;

    const flight = await Flight.findByPk(flightId);
    if (!flight) {
      return res.status(404).json({ error: "Flight not found" });
    }

    let parsedDate = null;

    // ✅ Xử lý phần time_flight giống /add
    if (time_flight) {
      // Nếu client gửi dạng ISO (có chữ "T")
      if (time_flight.includes("T")) {
        const date = new Date(time_flight);
        if (isNaN(date.getTime())) {
          return res.status(400).json({ error: "Định dạng time_flight không hợp lệ" });
        }

        // Chuyển từ UTC sang +7 (giờ Việt Nam)
        date.setHours(date.getHours() + 7);

        parsedDate = date;
      } else {
        // Nếu gửi dạng "YYYY-MM-DD HH:mm"
        const date = new Date(time_flight);
        if (isNaN(date.getTime())) {
          return res.status(400).json({ error: "Định dạng time_flight không hợp lệ" });
        }
        parsedDate = date;
      }
    }

    // ✅ Ép kiểu price sang integer
    const parsedPrice = parseInt(price, 10);
    if (isNaN(parsedPrice)) {
      return res.status(400).json({ error: "Giá vé (price) không hợp lệ" });
    }

    // ✅ Cập nhật flight
    await flight.update({
      time_flight: parsedDate || flight.time_flight,
      price: parsedPrice,
      status,
      air_id,
      end_airport_id,
    });

    res.json({
      message: "✈️ Cập nhật chuyến bay thành công",
      flight,
    });
  } catch (error) {
    console.error("Error updating flight:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});





//DELETE delete flight
router.delete("/delete/:id", async (req, res) => {
  try {
    const flight = await Flight.findByPk(req.params.id);
    if (!flight) {
      return res.status(404).json({ error: "Flight not found" });
    }
    await flight.destroy();
    res.status(200).send();
  } catch (error) {
    console.error("Error deleting flight:", error);
    if (err.name === 'SequelizeForeignKeyConstraintError') {
      return res.status(409).json({ 
        message: "Không thể xóa: Chuyến bay này đã có vé bán hoặc dữ liệu đặt chỗ liên quan!" 
      });
    }
    res.status(500).json({ error: "Internal server error" });
  }
});


// GET flight by id
router.post("/search", async (req, res) => {
  try {
    const { fromCity, toCity, date, passengers, seatClass } = req.body;
    if (!fromCity || !toCity || !date) {
      return res.status(400).json({ error: "Thiếu tham số fromCity, toCity hoặc date" });
    }
    // Dùng COLLATE để bỏ qua dấu và hoa/thường
    const fromCityObj = await City.findOne({
      where: literal(`[name] COLLATE SQL_Latin1_General_CP1_CI_AI LIKE N'%${fromCity.trim()}%'`),
    });
    const toCityObj = await City.findOne({
      where: literal(`[name] COLLATE SQL_Latin1_General_CP1_CI_AI LIKE N'%${toCity.trim()}%'`),
    });
    if (!fromCityObj || !toCityObj) {
      return res.status(404).json({ error: "Không tìm thấy thành phố khởi hành hoặc đến" });
    }
    // Lấy danh sách sân bay
    const fromAirports = await Airport.findAll({
      where: { city_id: fromCityObj.id },
      attributes: ["id", "name"],
    });
    const toAirports = await Airport.findAll({
      where: { city_id: toCityObj.id },
      attributes: ["id", "name"],
    });
    if (fromAirports.length === 0 || toAirports.length === 0) {
      return res.status(404).json({ error: "Không có sân bay phù hợp trong thành phố này" });
    }
    // ✅ Chuyển đúng múi giờ VN → UTC
    const startDate = dayjs.utc(date).startOf("day"); // 2025-11-05T00:00:00Z
    const endDate = dayjs.utc(date).endOf("day");     // 2025-11-05T23:59:59Z

    //============================ĐÂY LÀ ĐOẠN LẤY CÁC FLIGHT THOẢ ĐIỀU KIỆN============================
    const flights = await Flight.findAll({
      where: {
        start_airport_id: { [Op.in]: fromAirports.map((a) => a.id) },
        end_airport_id: { [Op.in]: toAirports.map((a) => a.id) },
        time_flight: { [Op.between]: [startDate.toDate(), endDate.toDate()] },
        status: 0, 
      },
      include: [
        {
          model: Airport,
          as: "startAirport",
          attributes: ["id", "name"],
          include: [{ model: City, attributes: ["name"] }],
        },
        {
          model: Airport,
          as: "endAirport",
          attributes: ["id", "name"],
          include: [{ model: City, attributes: ["name"] }],
        },
      ],
      order: [["time_flight", "ASC"]],
    });
    //Lọc ra những chuyến bay có đủ ghế trống theo seatClass
    const validFlights = [];
    for (const flight of flights) {
      // Lấy airportPlane tương ứng với sân bay khởi hành của flight
      const airportPlanes = await AirportPlane.findAll({
        where: { id: flight.air_id },
        include: [
          {
            model: Seat,
            include: [
              {
                model: SeatAir,
                where: { class: seatClass },
                attributes: ['class', 'price'], // lấy giá ghế theo hạng
              },
            ],
            where: { status: 0 }, // Chỉ lấy ghế trống
          },
        ],
      });

      // Đếm tổng số ghế trống hợp lệ (đúng class, đúng status)
      const availableSeats = airportPlanes.flatMap((ap) => ap.Seats).length;
      const seatPrice = airportPlanes[0]?.Seats[0]?.Seat_air?.price || 0;
      const passengerCount = parseInt(passengers, 10);
      if (availableSeats >= passengerCount) {
        validFlights.push({
          ...flight.toJSON(),
          availableSeats,
          passengers: passengerCount,
          seatClass,
          seatPrice,
          totalPrice: seatPrice * passengerCount,
        });
      }
    }
    console.log("===================", validFlights);
    // console.log("flights:", validFlights);
    // console.log("passengers:", passengers);
    return res.json({
      fromCity: fromCityObj.name,
      toCity: toCityObj.name,
      total: flights.length,
      flights: validFlights,
    });
  } catch (error) {
    console.error("❌ Search flight error:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});


router.get("/popular", async (req, res) => {
  try {
    console.log("Lấy flights top seats");
    // JOIN Flight -> AirportPlane -> Seat để đếm số ghế trống
    const flights = await Flight.findAll({
      include: [
        {
          model: AirportPlane,
           as: "airportPlane",
          include: [
            {
              model: Seat,
              where: { status: 1 }, // CHỈ LẤY GHẾ TRỐNG
              required: false
            }
          ]
        },
        { model: Airport, as: "startAirport" },
        { model: Airport, as: "endAirport" }
      ]
    });

    // Tính lại số seat = 1
    const result = flights
      .map((f) => {
        const seatCount = f.AirportPlane?.Seats?.length || 0;
        return {
          id: f.id,
          price: f.price,
          time_flight: f.time_flight,
          startAirport: f.startAirport,
          endAirport: f.endAirport,
          airportPlane: f.AirportPlane,
          emptySeats: seatCount
        };
      })
      .sort((a, b) => b.emptySeats - a.emptySeats).slice(0, 6); 

    res.json(result);

  } catch (error) {
    console.error("Lỗi lấy flights top seats:", error);
    res.status(500).json({ error: "Lỗi server" });
  }
});


//GET search flight
// router.post("/search", async (req, res) => {
//   try {
//     const { fromCity, toCity, date } = req.body;

//     // 🧩 Kiểm tra input
//     if (!fromCity || !toCity || !date) {
//       return res
//         .status(400)
//         .json({ error: "Thiếu tham số fromCity, toCity hoặc date" });
//     }

//     // 🏙️ Tìm city (không phân biệt hoa thường)
//     const fromCityObj = await City.findOne({
//       where: where(fn("LOWER", col("name")), Op.like, `%${fromCity.toLowerCase()}%`),
//     });
//     const toCityObj = await City.findOne({
//       where: where(fn("LOWER", col("name")), Op.like, `%${toCity.toLowerCase()}%`),
//     });
//     console.log("fromCity:", fromCity);
//     console.log("toCity:", toCity);
//     console.log("fromCityObj:", fromCityObj);
//     console.log("toCityObj:", toCityObj);

//     if (!fromCityObj || !toCityObj) {
//       return res
//         .status(404)
//         .json({ error: "Không tìm thấy thành phố khởi hành hoặc đến" });
//     }

//     // ✈️ Lấy các sân bay thuộc 2 thành phố
//     const [fromAirports, toAirports] = await Promise.all([
//       Airport.findAll({
//         where: { city_id: fromCityObj.id },
//         attributes: ["id", "name"],
//       }),
//       Airport.findAll({
//         where: { city_id: toCityObj.id },
//         attributes: ["id", "name"],
//       }),
//     ]);

//     if (fromAirports.length === 0 || toAirports.length === 0) {
//       return res
//         .status(404)
//         .json({ error: "Không có sân bay phù hợp trong thành phố này" });
//     }

//     // 📅 Tạo khoảng thời gian trong ngày
//     const startOfDay = new Date(date);
//     startOfDay.setHours(0, 0, 0, 0);
//     const endOfDay = new Date(date);
//     endOfDay.setHours(23, 59, 59, 999);

//     // 🛫 Tìm chuyến bay
//     const flights = await Flight.findAll({
//       where: {
//         start_airport_id: { [Op.in]: fromAirports.map((a) => a.id) },
//         end_airport_id: { [Op.in]: toAirports.map((a) => a.id) },
//         time_flight: {
//           [Op.between]: [startOfDay, endOfDay],
//         },
//       },
//       include: [
//         {
//           model: Airport,
//           as: "departureAirport",
//           attributes: ["id", "name"],
//           include: [{ model: City, as: "city", attributes: ["name"] }],
//         },
//         {
//           model: Airport,
//           as: "arrivalAirport",
//           attributes: ["id", "name"],
//           include: [{ model: City, as: "city", attributes: ["name"] }],
//         },
//       ],
//       order: [["time_flight", "ASC"]],
//     });

//     return res.json({
//       fromCity: fromCityObj.name,
//       toCity: toCityObj.name,
//       total: flights.length,
//       flights,
//     });
//   } catch (error) {
//     console.error("❌ Search flight error:", error);
//     res.status(500).json({ error: "Internal server error" });
//   }
// });
export default router;