import express from 'express';
import Airport from '../models/airport.model.js';
import Customer from '../models/customer.model.js';
import Staff from '../models/staff.model.js';
import bcrypt from "bcrypt";
import City from '../models/city.model.js';
import Air from '../models/air.model.js';
import AirportPlane from '../models/airportplane.model.js';

const router = express.Router();

//GET all airport
router.get("/list", async (req, res) => {
  try {
    const airports = await Airport.findAll();
    res.json(airports);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

//GET : staff by airportId
router.get("/:airportId", async (req, res) => {
  try {
    const airportId = req.params.airportId;
    const staff = await Staff.findAll({
      where: { airport_id: airportId },
      include: [{ model: Customer }]
    });
    res.json(staff);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

//POST : add staff to airport
// POST : add staff to airport
router.post("/:airportId/addstaff", async (req, res) => {
  try {
    const { airportId } = req.params;
    const data = { ...req.body };

    // 1. Hash mật khẩu
    if (data.password) {
      data.password = await bcrypt.hash(data.password, 10);
    }

    const customerCount = await Customer.count();
    let newCustomerId = null;

    for (let i = 1; i <= customerCount + 100; i++) { 
      const existing = await Customer.findByPk(i.toString());
      if (!existing) {
        newCustomerId = i.toString();
        break; // Thoát vòng lặp ngay
      }
    }

    data.id = newCustomerId;

    // 3. Tạo Customer với ID vừa tìm được
    const customer = await Customer.create(data);

    // 4. Tạo Staff liên kết
    const staff = await Staff.create({
      customer_id: data.id,
      airport_id: airportId
    });

    res.status(201).json({ customer, staff });

  } catch (err) {
    console.error("Lỗi thêm nhân viên:", err);
    res.status(500).json({ error: err.message });
  }
});
//PUT : update staff
router.put("/:airportId/editstaff/:customerId", async (req, res) => {
  try {
    const { airportId, customerId } = req.params;
    const data = { ...req.body };

    // Tìm staff hiện tại
    const staff = await Staff.findOne({ where: { customer_id: customerId, airport_id: airportId }, include: Customer });
    if (!staff) {
      return res.status(404).json({ error: "Staff not found" });
    }


    // Cập nhật thông tin customer (nếu có)
    await Customer.update(data, {
      where: { id: staff.customer_id },
    });

    // Cập nhật airport_id cho staff (nếu có)
    await Staff.update(
      { airport_id: airportId },
      { where: { customer_id: customerId } }
    );

    const updatedStaff = await Staff.findOne({ where: { customer_id: customerId, airport_id: airportId }, include: Customer });

    res.status(200).json({
      message: "Staff updated successfully",
      staff: updatedStaff,
    });
  } catch (err) {
    console.error("Error updating staff:", err);
    res.status(500).json({ error: err.message });
  }
});


//DELETE : delete staff
// DELETE : delete staff
router.delete("/:airportId/deletestaff/:customerId", async (req, res) => {
  try {
    const { airportId, customerId } = req.params;

    // 1. Kiểm tra xem staff có tồn tại không
    const staff = await Staff.findOne({ 
      where: { customer_id: customerId, airport_id: airportId } 
    });

    if (!staff) {
      return res.status(404).json({ message: "Nhân viên không tồn tại trong sân bay này." });
    }

    // 2. Xóa bảng Staff trước (bảng con)
    await Staff.destroy({ 
      where: { customer_id: customerId, airport_id: airportId } 
    });

    // 3. Xóa bảng Customer (bảng cha)
    // Nếu Customer này đang có dữ liệu ở bảng khác (VD: Vé, Hóa đơn...), lệnh này sẽ gây lỗi Foreign Key
    await Customer.destroy({ where: { id: customerId } });

    res.status(200).json({ message: "Xóa nhân viên thành công!" });

  } catch (err) {
    console.error("Error deleting staff:", err);

    // --- BẮT LỖI KHÓA NGOẠI TẠI ĐÂY ---
    if (err.name === 'SequelizeForeignKeyConstraintError') {
      // Trả về lỗi 409 (Conflict) hoặc 400 (Bad Request)
      return res.status(409).json({ 
        message: "Không thể xóa: Nhân viên này đang có dữ liệu liên quan (Vé, Lịch sử đặt chỗ, v.v.)!" 
      });
    }

    // Các lỗi khác
    res.status(500).json({ message: "Lỗi hệ thống: " + err.message });
  }
});

//POST create new airport
router.post("/create", async (req, res) => {
   try {
    const { id, name, city_id } = req.body;
    console.log("Creating airport with data:", req.body);
    // 1. Validate dữ liệu cơ bản
    if (!id || !name || !city_id) {
      return res.status(400).json({ message: "Vui lòng nhập đầy đủ: Mã sân bay, Tên và Mã thành phố" });
    }

    // 2. Kiểm tra xem ID (Mã sân bay) đã tồn tại chưa
    const existingAirport = await Airport.findByPk(id);
    if (existingAirport) {
      return res.status(409).json({ message: "Mã sân bay này đã tồn tại!" });
    }

    // 3. Kiểm tra city_id có tồn tại không (Optional - nếu muốn chặt chẽ hơn)
    const existingCity = await City.findByPk(city_id);
    if (!existingCity) {
      return res.status(404).json({ message: "Mã thành phố không tồn tại!" });
    }
    // 4. Tạo mới
    const newAirport = await Airport.create({
      id: id,
      name: name,
      city_id: city_id
    });

    res.status(201).json({
        message: "Thêm sân bay thành công!",
        data: newAirport
    });

  } catch (err) {
    console.error("Error create airport:", err);
    res.status(500).json({ error: err.message });
  }
});

//PUT update airport
router.put("/update/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const [updated] = await Airport.update(req.body, {
      where: { id }
    });
    if (updated) {
      const updatedAirport = await Airport.findByPk(id);
      res.status(200).json(updatedAirport);
    } else {
      res.status(404).json({ message: "Airport not found" });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

//GET get airport by id
router.get("/get/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const airport = await Airport.findByPk(req.params.id, {
      include: [
        {
          model: City,
          attributes: ["id", "name"], // chỉ lấy id + name
        },
      ],
    });
    // Đếm staff theo airport_id
    const staffCount = await Staff.count({
      where: { airport_id: req.params.id }
    });
    const airCount = await AirportPlane.count({
      where: { airport_id: req.params.id }
    });
    const planeCount = await AirportPlane.count({
      where: { airport_id: req.params.id }
    });
    if (airport) {
      res.status(200).json({...airport.toJSON(), staffCount: staffCount, planeCount: planeCount });
    } else {
      res.status(404).json({ message: "Airport not found" });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});
router.delete("/delete/:id", async (req, res) => {
  try {
    const { id } = req.params;

    // Cố gắng xóa
    const deleted = await Airport.destroy({ where: { id } });

    if (deleted) {
      res.status(200).json({ message: "Xóa sân bay thành công!" });
    } else {
      res.status(404).json({ message: "Không tìm thấy sân bay để xóa." });
    }
  } catch (err) {
    // Kiểm tra lỗi ràng buộc khóa ngoại (SequelizeForeignKeyConstraintError)
    if (err.name === 'SequelizeForeignKeyConstraintError') {
      return res.status(400).json({ 
        message: "Không thể xóa sân bay này vì đang có dữ liệu liên quan (Nhân viên, Chuyến bay, Máy bay...)." 
      });
    }
    
    // Các lỗi khác
    console.error(err);
    res.status(500).json({ message: "Lỗi Server: " + err.message });
  }
});
export default router;
