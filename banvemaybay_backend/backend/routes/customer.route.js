import express from "express";
import Customer from "../models/customer.model.js";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { authMiddleware } from "../middleware/auth.js";
import nodemailer from "nodemailer";
import multer from "multer";
import cloudinary from "../config/cloudinary.js";
import fs from "fs";
import Staff from "../models/staff.model.js";
import BlacklistToken from "../models/blacklist_token.model.js";
const router = express.Router();
const JWT_SECRET = "banvemaybay-secret";
const JWT_REFRESH_SECRET = "banvemaybay-refresh";

// GET all customers
router.get("/list", async (req, res) => {
  try {
    const customers = await Customer.findAll();
    res.json(customers);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET verify email
router.get("/verify", async (req, res) => {
  try {
    const { token } = req.query;
    const decoded = jwt.verify(token, "email-secret");
    console.log(decoded);
    const customer = await Customer.findByPk(decoded.id);
    if (!customer) {
      return res.status(400).send(`
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <title>Lỗi xác thực</title>
          <style>
            body {
              font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
              display: flex;
              justify-content: center;
              align-items: center;
              min-height: 100vh;
              margin: 0;
              background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            }
            .container {
              background: white;
              padding: 40px;
              border-radius: 16px;
              box-shadow: 0 20px 60px rgba(0,0,0,0.3);
              text-align: center;
              max-width: 400px;
            }
            .icon {
              font-size: 64px;
              margin-bottom: 20px;
            }
            h1 {
              color: #e53e3e;
              margin: 0 0 16px 0;
            }
            p {
              color: #666;
              line-height: 1.6;
            }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="icon">❌</div>
            <h1>Lỗi xác thực</h1>
            <p>Người dùng không tồn tại trong hệ thống.</p>
          </div>
        </body>
        </html>
      `);
    }

    // Kiểm tra nếu đã xác thực rồi
    if (customer.isVerifyed) {
      return res.send(`
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <title>Đã xác thực</title>
          <style>
            body {
              font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
              display: flex;
              justify-content: center;
              align-items: center;
              min-height: 100vh;
              margin: 0;
              background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            }
            .container {
              background: white;
              padding: 40px;
              border-radius: 16px;
              box-shadow: 0 20px 60px rgba(0,0,0,0.3);
              text-align: center;
              max-width: 400px;
            }
            .icon {
              font-size: 64px;
              margin-bottom: 20px;
            }
            h1 {
              color: #48bb78;
              margin: 0 0 16px 0;
            }
            p {
              color: #666;
              line-height: 1.6;
            }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="icon">✅</div>
            <h1>Tài khoản đã được xác thực</h1>
            <p>Email của bạn đã được xác thực trước đó.</p>
          </div>
        </body>
        </html>
      `);
    }

    // Lưu trạng thái xác thực
    customer.isVerifyed = true;
    await customer.save();

    // Kiểm tra User-Agent để xác định nguồn request
    const userAgent = req.headers['user-agent'] || '';
    const isFromMobileApp = userAgent.toLowerCase().includes('dart') || // Flutter default
      userAgent.toLowerCase().includes('flutter') ||
      req.headers['x-app-platform'] === 'mobile'; // Custom header

    if (isFromMobileApp) {
      // Redirect về app nếu là từ mobile app
      return res.redirect(`myapp://verify?token=${token}&success=true`);
    } else {
      // Hiển thị trang web đẹp nếu là từ browser
      return res.send(`
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="UTF-8">
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <title>Xác thực thành công</title>
          <style>
            * {
              margin: 0;
              padding: 0;
              box-sizing: border-box;
            }
            body {
              font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
              display: flex;
              justify-content: center;
              align-items: center;
              min-height: 100vh;
              background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
              padding: 20px;
            }
            .container {
              background: white;
              padding: 50px 40px;
              border-radius: 20px;
              box-shadow: 0 20px 60px rgba(0,0,0,0.3);
              text-align: center;
              max-width: 450px;
              width: 100%;
              animation: slideUp 0.5s ease-out;
            }
            @keyframes slideUp {
              from {
                opacity: 0;
                transform: translateY(30px);
              }
              to {
                opacity: 1;
                transform: translateY(0);
              }
            }
            .icon {
              width: 80px;
              height: 80px;
              background: linear-gradient(135deg, #48bb78, #38a169);
              border-radius: 50%;
              display: flex;
              align-items: center;
              justify-content: center;
              margin: 0 auto 24px;
              font-size: 48px;
              animation: checkmark 0.6s ease-in-out 0.3s both;
            }
            @keyframes checkmark {
              0% {
                transform: scale(0) rotate(45deg);
                opacity: 0;
              }
              50% {
                transform: scale(1.2) rotate(45deg);
              }
              100% {
                transform: scale(1) rotate(0deg);
                opacity: 1;
              }
            }
            h1 {
              color: #2d3748;
              font-size: 28px;
              margin-bottom: 16px;
              font-weight: 600;
            }
            p {
              color: #718096;
              font-size: 16px;
              line-height: 1.6;
              margin-bottom: 8px;
            }
            .email {
              color: #667eea;
              font-weight: 600;
              margin-bottom: 24px;
            }
            .info-box {
              background: #f7fafc;
              border-left: 4px solid #48bb78;
              padding: 16px;
              border-radius: 8px;
              text-align: left;
              margin-top: 24px;
            }
            .info-box p {
              color: #4a5568;
              font-size: 14px;
              margin-bottom: 0;
            }
            .close-instruction {
              margin-top: 24px;
              padding: 12px;
              background: #edf2f7;
              border-radius: 8px;
              color: #4a5568;
              font-size: 14px;
            }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="icon">✓</div>
            <h1>Xác thực thành công! 🎉</h1>
            <p>Email của bạn đã được xác thực.</p>
            <p class="email">${customer.email}</p>
            
            <div class="info-box">
              <p><strong>✅ Tài khoản đã được kích hoạt</strong></p>
              <p style="margin-top: 8px;">Bạn có thể đăng nhập vào ứng dụng và sử dụng đầy đủ các tính năng.</p>
            </div>

            <div class="close-instruction">
              📱 Nếu bạn đang mở link này từ thiết bị khác, vui lòng quay lại ứng dụng trên điện thoại của bạn để đăng nhập.
            </div>
          </div>
        </body>
        </html>
      `);
    }
  } catch (err) {
    console.error("Verification error:", err);
    return res.status(400).send(`
      <!DOCTYPE html>
      <html>
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Lỗi xác thực</title>
        <style>
          body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
          }
          .container {
            background: white;
            padding: 40px;
            border-radius: 16px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            text-align: center;
            max-width: 400px;
          }
          .icon {
            font-size: 64px;
            margin-bottom: 20px;
          }
          h1 {
            color: #e53e3e;
            margin: 0 0 16px 0;
          }
          p {
            color: #666;
            line-height: 1.6;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="icon">⚠️</div>
          <h1>Token không hợp lệ</h1>
          <p>Link xác thực không hợp lệ hoặc đã hết hạn. Vui lòng thử lại hoặc yêu cầu gửi lại email xác thực.</p>
        </div>
      </body>
      </html>
    `);
  }
});

// POST create customer
// cấu hình multer
// multer lưu tạm vào /uploads
const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, "uploads/"),
  filename: (req, file, cb) => cb(null, Date.now() + "-" + file.originalname),
});
const upload = multer({ storage });

router.post("/add", upload.single("avatar"), async (req, res) => {
  try {
    const data = { ...req.body };
    const existedEmail = await Customer.findOne({
      where: { email: data.email },
    });

    if (existedEmail) {
      return res.status(400).json({ message: "Email đã tồn tại!" });
    }
    const existedUsername = await Customer.findOne({
      where: { username: data.username },
    });

    if (existedUsername) {
      return res.status(400).json({ message: "Username đã tồn tại!" });
    }
    if (data.password) {
      data.password = await bcrypt.hash(data.password, 10);
    }
    const customerCount = await Customer.count();
    let newCustomerId = null;

    for (let i = 1; i <= customerCount + 1; i++) {
      const existing = await Customer.findByPk(i.toString());
      if (!existing) {
        newCustomerId = i.toString();
        break;
      }
    }
    data.id = newCustomerId;
    data.role = parseInt(data.role);

    //Gán avatar (nếu có file upload)
    // upload ảnh lên Cloudinary
    if (req.file) {
      const result = await cloudinary.uploader.upload(req.file.path, {
        folder: "avatars", // ảnh nằm trong thư mục 'avatars' trên Cloudinary
      });
      data.avatar = result.secure_url; // lấy link ảnh đã upload
      data.avatar_public_id = result.public_id;
      fs.unlinkSync(req.file.path); // xóa file tạm
    }
    // Convert chuỗi sang Date cho chắc chắn
    if (data.dob) {
      data.dob = new Date(data.dob);
    }
    const customer = await Customer.create(data);

    // Tạo JWT token xác thực email
    const token = jwt.sign({ id: customer.id }, "email-secret", { expiresIn: "1d" });
    console.log("Customer ID : ", customer.id);
    // Gửi mail xác thực
    const transporter = nodemailer.createTransport({
      service: "gmail",
      auth: {
        user: "lethanhkhai.career@gmail.com",
        pass: "gwar jzgz pdxh ppzs",
      },
    });

    const verifyLink = `http://10.145.122.15:4444/api/customers/verify?token=${token}`;

    await transporter.sendMail({
      from: "lethanhkhai.career@gmail.com",
      to: customer.email,
      subject: "Xác thực tài khoản",
      html: `
        <p>Click vào nút bên dưới để xác thực tài khoản:</p>
        <p>
          <a href="${verifyLink}" 
            style="background:#4CAF50;color:white;padding:10px 20px;text-decoration:none;border-radius:5px;">
            Xác thực ngay
          </a>
        </p>
        <p>Nếu nút không hoạt động, copy link sau và dán vào trình duyệt:</p>
        <p><a href="${verifyLink}">${verifyLink}</a></p>
      `,
    });


    res.status(201).json({ message: "Đăng ký thành công. Vui lòng xác thực email!" });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});


// PUT update customer
router.put("/update/:id", upload.single("avatar"), async (req, res) => {
  try {
    const { id } = req.params;
    const data = { ...req.body };
    const cus = await Customer.findByPk(id);
    console.log("Cập nhật customer ID:", id);
    if (req.file) {
      console.log("📸 Đang xử lý ảnh avatar mới...==============================================");
      if (cus.avatar_public_id) {
        console.log("📸 Đang xử lý ảnh avatar mới 123123123...==============================================");
        try {
          await cloudinary.uploader.destroy(cus.avatar_public_id);
          console.log("🗑️ Đã xóa ảnh cũ:", cus.avatar_public_id);
        } catch (err) {
          console.error("⚠️ Lỗi khi xóa ảnh cũ:", err);
        }
      }
      console.log("📸 Đang xử lý ảnh avatar mới 45645645645645654...==============================================");
      const result = await cloudinary.uploader.upload(req.file.path, {
        folder: "avatars", // ảnh nằm trong thư mục 'avatars' trên Cloudinary
      });
      data.avatar = result.secure_url; // lấy link ảnh đã upload
      data.avatar_public_id = result.public_id;
      console.log("📸 Ảnh mới đã được tải lên Cloudinary:", result.secure_url);
      fs.unlinkSync(req.file.path); // xóa file tạm
      console.log("📸 File tạm đã được xóa:", req.file.path);
    }
    data.role = parseInt(data.role);
    console.log("🔄 Dữ liệu cập nhật:", data);
    if (cus.role === 3 && data.role !== 3) {
      await Staff.destroy({ where: { customer_id: id } });
    }
    await Customer.update(data, { where: { id: id } },);
    console.log("🔄 Cập nhật database thành công.");
    console.log("✅ Cập nhật dữ liệu thành công cho customer ID:", id);
    res.json({
      message: "✅ Cập nhật thành công!",
      customer: cus,
    });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.put("/update-avatar/:id", upload.single("avatar"), async (req, res) => {
  try {
    const { id } = req.params;

    const cus = await Customer.findByPk(id);
    if (!cus) {
      return res.status(404).json({ error: "Customer không tồn tại!" });
    }

    // Không có file upload
    if (!req.file) {
      return res.status(400).json({ error: "Không có file ảnh được gửi lên!" });
    }

    // 1. Xóa ảnh cũ trên Cloudinary nếu có
    if (cus.avatar_public_id) {
      try {
        await cloudinary.uploader.destroy(cus.avatar_public_id);
        console.log("🗑️ Đã xóa avatar cũ:", cus.avatar_public_id);
      } catch (err) {
        console.error("⚠️ Lỗi khi xóa ảnh cũ:", err.message);
      }
    }

    // 2. Upload ảnh mới
    const uploaded = await cloudinary.uploader.upload(req.file.path, {
      folder: "avatars",
    });

    // 3. Cập nhật database
    await cus.update({
      avatar: uploaded.secure_url,
      avatar_public_id: uploaded.public_id,
    });

    // 4. Xóa file tạm
    fs.unlinkSync(req.file.path);

    res.json({
      message: "✅ Cập nhật avatar thành công!",
      avatar: uploaded.secure_url,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: err.message });
  }
});

// DELETE customer
router.delete("/delete/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const cus = await Customer.findByPk(id);
    if (cus.role == 3) {
      await Staff.destroy({ where: { customer_id: id } });
    }
    if (cus.avatar_public_id) {
      await cloudinary.uploader.destroy(cus.avatar_public_id);
    }
    const deleted = await Customer.destroy({ where: { id } });
    if (!deleted) return res.status(404).json({ error: "Customer not found" });
    res.json({ message: "Customer deleted successfully" });
  } catch (err) {
     if (err.name === 'SequelizeForeignKeyConstraintError') {
      return res.status(409).json({ 
        message: "Không thể xóa: Tài khoản này đang có dữ liệu liên quan (Vé, Hóa đơn, Staff...)!" 
      });
    }
    res.status(500).json({ error: err.message });
  }
});

//LOGIN
// routes/customer.js (login route)
router.post("/login", async (req, res) => {
  try {
    const { username, password } = req.body;

    // Tìm customer, include staff nếu có
    const customer = await Customer.findOne({
      where: { username },
      include: [
        {
          model: Staff,
          required: false,
        },
      ],
    });

    if (!customer)
      return res
        .status(401)
        .json({ success: false, message: "Tài khoản không tồn tại" });

    const isMatch = await bcrypt.compare(password, customer.password);
    if (!isMatch)
      return res
        .status(401)
        .json({ success: false, message: "Sai mật khẩu" });
    console.log("Customer : ", customer);
    if (!customer.isVerifyed) {
      return res.status(403).json({
        success: false,
        message: "Tài khoản chưa được xác thực. Vui lòng kiểm tra email để xác thực tài khoản.",
        code: "NOT_VERIFIED"
      });
    }
    // Chuẩn bị payload JWT
    const payload = {
      id: customer.id,
      username: customer.username,
      email: customer.email,
      role: customer.role,
      name: customer.name,
      avatar: customer.avatar,
      ...(customer.role === 3 && customer.Staff
        ? { staff: customer.Staff } // include staff nếu role = 3
        : {}),
    };

    const token = jwt.sign(payload, JWT_SECRET, { expiresIn: "1h" });
    const refreshToken = jwt.sign(payload, JWT_REFRESH_SECRET, {
      expiresIn: "7d",
    });

    return res.json({
      success: true,
      token,
      refreshToken,
      customer: payload,
    });
  } catch (err) {
    console.error("🔥 Lỗi login:", err);
    return res.status(500).json({ success: false, message: "Lỗi server" });
  }
});




// logout route (giữ authMiddleware)
router.post("/logout", authMiddleware, async (req, res) => {
  try {
    const header = req.headers["authorization"];
    const token = header.split(" ")[1];
    console.log("Token to blacklist:", token);

    const decoded = req.user;
    const expiredAt = new Date(decoded.exp * 1000);

    //Lấy số lượng hiện tại rồi +1
    const count = await BlacklistToken.count();
    const newId = (count + 1).toString();

    await BlacklistToken.create({
      id: newId,
      token,
      expireAt: expiredAt,
    });

    return res.json({ success: true, message: "Đăng xuất thành công" });
  } catch (err) {
    console.error("❌ Logout error:", err);
    return res.status(500).json({ success: false, message: "Lỗi server" });
  }
});




export default router;
