import express from "express";
import Payment from "../models/payment.model.js";
import Booking from "../models/booking.model.js";
import crypto from "crypto";
import payos from "../services/payOs.service.js";
import DetailBooking from "../models/detail_booking.model.js";
import Seat from "../models/seat.model.js";
import AirportPlane from "../models/airportplane.model.js";
import SeatAir from "../models/seat_air.model.js";
import sequelize from "../config/db.js";

const router = express.Router();

// Lấy tất cả payments (có join booking)
router.get("/", async (req, res) => {
  try {
    const payments = await Payment.findAll({ include: [Booking] });
    res.json(payments);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Lấy 1 payment theo id
// router.get("/:id", async (req, res) => {
//   try {
//     const payment = await Payment.findByPk(req.params.id, {
//       include: [Booking]
//     });
//     if (!payment) return res.status(404).json({ error: "Payment not found" });
//     res.json(payment);
//   } catch (error) {
//     res.status(500).json({ error: error.message });
//   }
// });

// Thêm payment
router.post("/", async (req, res) => {
  try {
    const newPayment = await Payment.create(req.body);
    res.status(201).json(newPayment);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Cập nhật payment
router.put("/:id", async (req, res) => {
  try {
    const payment = await Payment.findByPk(req.params.id);
    if (!payment) return res.status(404).json({ error: "Payment not found" });

    await payment.update(req.body);
    res.json(payment);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Xóa payment
router.delete("/:id", async (req, res) => {
  try {
    const payment = await Payment.findByPk(req.params.id);
    if (!payment) return res.status(404).json({ error: "Payment not found" });

    await payment.destroy();
    res.json({ message: "Payment deleted" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

router.post("/create-payment", async (req, res) => {
  try {
    const t = await sequelize.transaction(); // tạo transaction
    const { amount, description, flight, passengers, userId } = req.body;
    const orderCode = Date.now() + Math.floor(Math.random() * 1000);
    const paymentLink = await payos.paymentRequests.create({
      orderCode,
      amount,
      description: description || "Thanh toán vé máy bay",
      returnUrl: "https://bistable-thea-hyperexcursively.ngrok-free.dev/payment-success",
      cancelUrl: "https://bistable-thea-hyperexcursively.ngrok-free.dev/payment-cancel",
    });
    await Booking.create({
      id: orderCode.toString(),
      booking_date: Date.now(),
      status: 0,
      total_price: amount,
      customer_id: userId,
      flight_id: flight.id,
    });
    console.log("Flight Air ID : ", flight.air_id);
    console.log("Seat Class : ", flight.seatClass);
    // ✅ 3. Lấy danh sách ghế trống
    const availableSeats = await Seat.findAll({
      include: [
        {
          model: AirportPlane,
          where: { id: flight.air_id },
        },
        {
          model: SeatAir,
          where: { class: flight.seatClass },
        },
      ],
      where: { status: 0 },
      limit: passengers.length,
      transaction: t,
    });
    if (availableSeats.length < passengers.length) {
      throw new Error("Không đủ ghế trống cho chuyến bay này!");
    }
    // Tạo chi tiết booking cho từng hành khách
    for (let i = 0; i < passengers.length; i++) {
      const passenger = passengers[i];
      const seat = availableSeats[i];
      await DetailBooking.create(
        {
          booking_id: orderCode.toString(),
          seat_id: seat.Seat_air.id,
          price: seat.Seat_air.price,
          customer_name: `${passenger.lastName} ${passenger.firstName}`,
          dob: passenger.dob,
          sex: passenger.sex == "Nam" ? 0 : 1,
        },
        { transaction: t }
      );
      // Đánh dấu ghế đã tạm giữ
      seat.status = 2; // 2 = Đang giữ chỗ chờ thanh toán
      await seat.save({ transaction: t });
    }

    await Payment.create({
      id: orderCode.toString(),
      booking_id: orderCode.toString(),
      total_price: amount,
      method: 0,
      status: 0,
      payment_date: Date.now(),
    });
    // ✅ 5. COMMIT TRANSACTION
    await t.commit();
    res.json(
      paymentLink);
  } catch (err) {
    console.error("❌ Lỗi tạo link:", err);
    res.status(400).json({ error: err.message });
  }
});


//Poilling
router.get("/:orderCode", async (req, res) => {
  const { orderCode } = req.params;
  try {
    const booking = await Booking.findOne({ where: { id: orderCode } });
    console.log("djtmemay");
    if (!booking) return res.status(404).json({ status: "not_found" });
    if (booking.status === 1) {
      console.log("success");
      return res.json({ status: "success" });
    } else {
      console.log("pending");
      return res.json({ status: "pending" });
    }
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: "error" });
  }
});

// router.post("/create-payment", async (req, res) => {
//   try {
//     const { amount, description } = req.body;
//     const orderCode = Date.now();
//     const amountNum = Math.round(Number(amount));
//     if (!amountNum || amountNum < 1000) {
//       return res.status(400).json({ error: "Số tiền phải >= 1,000 VND" });
//     }

//     const NGROK_URL = "https://bistable-thea-hyperexcursively.ngrok-free.dev";
//     const body = {
//       orderCode,
//       amount: amountNum,
//       description: description || "Thanh toán vé máy bay",
//       returnUrl: `${NGROK_URL}/payment-success`,
//       cancelUrl: `${NGROK_URL}/payment-cancel`,
//       webhookUrl: `${NGROK_URL}/webhook/payOS`,
//     };

//     // build signature string following payOS doc
//     const stringToSign = buildSignatureString(body);
//     console.log("stringToSign:", stringToSign);
//     console.log("expectedSignature:", crypto.createHmac("sha256", process.env.PAYOS_CHECKSUM_KEY)
//       .update(stringToSign)
//       .digest("hex"));


//     const signature = crypto
//       .createHmac("sha256", process.env.PAYOS_CHECKSUM_KEY)
//       .update(stringToSign)
//       .digest("hex");

//     const requestBody = { ...body, signature };
//     console.log("Gửi tới PayOS (body):", requestBody);

//     const response = await payos.post("/v2/payment-requests", requestBody);
//     console.log("Phản hồi từ PayOS:", response.data);

//     res.status(200).json(response.data);
//   } catch (error) {
//     console.error("❌ Lỗi tạo link thanh toán:", error.response?.data || error.message);
//     res.status(400).json({
//       error: error.response?.data?.desc || "Không thể tạo link thanh toán",
//       details: error.response?.data,
//     });
//   }
// });
// function deepSortForSignature(obj) {
//   // sắp xếp key alphabet, giữ nguyên thứ tự phần tử trong mảng
//   if (obj === null || obj === undefined) return "";
//   if (Array.isArray(obj)) {
//     return obj.map((el) =>
//       typeof el === "object" && el !== null ? deepSortForSignature(el) : el
//     );
//   }
//   if (typeof obj === "object") {
//     const sorted = {};
//     Object.keys(obj)
//       .sort()
//       .forEach((k) => {
//         const v = obj[k];
//         if (v === null || v === undefined) sorted[k] = "";
//         else if (Array.isArray(v)) {
//           // giữ nguyên thứ tự phần tử, nhưng sắp xếp object bên trong phần tử
//           sorted[k] = v.map((el) =>
//             typeof el === "object" && el !== null ? deepSortForSignature(el) : el
//           );
//         } else if (typeof v === "object") {
//           sorted[k] = deepSortForSignature(v);
//         } else {
//           sorted[k] = v;
//         }
//       });
//     return sorted;
//   }
//   // primitive
//   return obj;
// }

// function buildSignatureString(obj) {
//   // PayOS yêu cầu thứ tự chính xác như thế này:
//   const keysInOrder = [
//     "amount",
//     "cancelUrl",
//     "description",
//     "orderCode",
//     "returnUrl",
//     "webhookUrl",
//   ];

//   const parts = [];

//   for (const key of keysInOrder) {
//     if (obj[key] !== undefined) {
//       const value = obj[key];
//       if (key === "items" && Array.isArray(value)) {
//         // items phải ở dạng [{name:...,quantity:...,price:...}]
//         const itemStrings = value.map(
//           (item) =>
//             `{name:${item.name},quantity:${item.quantity},price:${item.price}}`
//         );
//         parts.push(`${key}=[${itemStrings.join(",")}]`);
//       } else {
//         parts.push(`${key}=${value}`);
//       }
//     }
//   }

//   return parts.join("&");
// }


export default router;
