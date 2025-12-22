
// SQL Server configuration
import express from 'express';
import cors from 'cors';
import { Connection, Request } from 'tedious';
import sequelize from "./config/db.js";
import customerRoute from "./routes/customer.route.js";
import airRoute from "./routes/air.route.js";
import cityRoute from "./routes/city.route.js";
import airportRoute from "./routes/airport.route.js";
import flightRoute from "./routes/flight.route.js";
import seatRoute from "./routes/seat.route.js";
import bookingRoute from "./routes/booking.route.js";
import ticketRoute from "./routes/ticket.route.js";
import paymentRoute from "./routes/payment.route.js";
import detailBookingRoute from "./routes/detail_booking.route.js";
import airPortPlane from './routes/airport_plane.route.js';
import brand from './routes/brand.route.js';
import dayjs from "dayjs";
import utc from "dayjs/plugin/utc.js";
import timezone from "dayjs/plugin/timezone.js";
import "dotenv/config"; // ← BẮT BUỘC!
import Payment from './models/payment.model.js';
import Booking from './models/booking.model.js';
import DetailBooking from './models/detail_booking.model.js';
import Seat from './models/seat.model.js';
import crypto from "crypto";
import { where } from 'sequelize';
import AirportPlane from './models/airportplane.model.js';
import Flight from './models/flight.model.js';
import Ticket from './models/ticket.model.js';
import "./cronJobs/updateFlightStatus.js";
import Customer from './models/customer.model.js';
dayjs.extend(utc);
dayjs.extend(timezone);
const app = express();
app.use(cors());
app.post("/webhook/payOS", express.raw({ type: "application/json" }), async (req, res) => {
  try {
    const rawBody = req.body.toString();

    // Parse body JSON
    const data = JSON.parse(rawBody);

    // Lấy chữ ký từ body
    const signatureFromBody = data.signature;
    if (!signatureFromBody) {
      console.log("❌ Không có signature trong body!");
      return res.status(400).json({ error: "No signature" });
    }

    // Loại bỏ trường signature ra khỏi raw body để tính HMAC
    // Cách đơn giản: dùng regex thay thế (giữ nguyên định dạng JSON)
    const bodyWithoutSignature = rawBody.replace(/,"signature":"[a-f0-9]+"/, "");

    // Tính expected signature
    const expectedSignature = crypto
      .createHmac("sha256", process.env.PAYOS_CHECKSUM_KEY)
      .update(bodyWithoutSignature)
      .digest("hex");
    // ✅ Thanh toán thành công
    if (data.code === "00" && data.data?.code === "00") {
      const { orderCode, amount } = data.data;
      console.log(`💰 Thanh toán thành công! Order: ${orderCode}, Số tiền: ${amount}`);

      // Cập nhật Payment
      await Payment.update(
        { status: 1, payment_date: new Date() },
        { where: { id: orderCode.toString() } }
      );

      // Cập nhật Booking
      await Booking.update(
        { status: 1 },
        { where: { id: orderCode.toString() } }
      );
      // 2️⃣ Lấy record Booking vừa update
      const bk = await Booking.findOne({
        where: { id: orderCode.toString() },
        include: [{ model: Customer, attributes: ["id", "name"] }],
      });
      console.log("BK : ", bk);
      // 3️⃣ Lấy Flight
      const fl = await Flight.findOne({ where: { id: bk.flight_id } });
      console.log("FL : ", fl);
      // 4️⃣ Lấy AirportPlane
      const apl = await AirportPlane.findOne({ where: { id: fl.air_id } });
      console.log("APL : ", apl);
      // Cập nhật ghế
      const details = await DetailBooking.findAll({
        where: { booking_id: orderCode.toString() },
      });


      for (const detail of details) {
        await Seat.update({ status: 1 }, { where: { seat_id: detail.seat_id, airport_plane_id: apl.id } });
      }
      const ticketData = {
        id:orderCode.toString(),
        flight_date: fl.time_flight,
        payment_date: Date.now(),
        customer_id: bk.customer_id,
        customer_name: bk.Customer?.name,
        flight_id: bk.flight_id,
        booking_id: bk.id
      };
      const ticket = await Ticket.create(ticketData);
    }


    res.status(200).json({ success: true });
  } catch (error) {
    console.error("❌ Lỗi webhook:", error);
    res.status(500).json({ error: "Server error" });
  }
});


app.use(express.json());
// // tạo folder uploads nếu chưa có (multer sẽ lưu tạm)
// import fs from "fs";
// const uploadsDir = path.join(process.cwd(), "uploads");
// if (!fs.existsSync(uploadsDir)) fs.mkdirSync(uploadsDir, { recursive: true });
app.use("/api/customers", customerRoute);
app.use("/api/bookings", bookingRoute);
app.use("/api/seats", seatRoute);
app.use("/api/airports", airportRoute);
app.use("/api/cities", cityRoute);
app.use("/api/tickets", ticketRoute);
app.use("/api/air", airRoute);
app.use("/api/flights", flightRoute);
app.use("/api/payments", paymentRoute);
app.use("/api/detail-bookings", detailBookingRoute);
app.use("/api/airport-planes", airPortPlane);
app.use("/api/brands", brand);

// server.js
app.get("/payment-success", (req, res) => {
  const orderCode = req.query.orderCode || "Không có";
  const status = req.query.status || "Không xác định";
  res.send(`
    <h1>Thanh toán thành công!</h1>
    <p>Mã đơn: <strong>${orderCode}</strong></p>
    <p>Trạng thái: <strong>${status}</strong></p>
    <p><a href="/">Quay lại trang chủ</a></p>
  `);
});

app.get("/payment-cancel", (req, res) => {
  const orderCode = req.query.orderCode || "Không có";
  res.send(`
    <h1>Thanh toán bị hủy!</h1>
    <p>Mã đơn: <strong>${orderCode}</strong></p>
  `);
});

sequelize.authenticate()
  .then(() => console.log("✅ Connected to SQL Server"))
  .catch(err => console.error("❌ Connection error:", err));



app.listen(4444, "0.0.0.0", () => {
  console.log("Server is running on port 4444");
});