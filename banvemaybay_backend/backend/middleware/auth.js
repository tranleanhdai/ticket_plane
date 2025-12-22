import jwt from "jsonwebtoken";
import BlacklistToken from "../models/blacklist_token.model.js";

const JWT_SECRET = "banvemaybay-secret";
const JWT_REFRESH_SECRET = "banvemaybay-refresh";
const ACCESS_EXPIRES_IN = "1h";

export const authMiddleware = async (req, res, next) => {
  try {
    const header = req.headers["authorization"];
    const refreshHeader = req.headers["x-refresh-token"];
    console.log("🟡 Access Token:", header);
    console.log("🟢 Refresh Token:", refreshHeader);
    if (!header)
      return res.status(401).json({ success: false, message: "Thiếu token" });
    console.log("đã qua header");
    const token = header.split(" ")[1];
    if (!token)
      return res.status(401).json({ success: false, message: "Token không hợp lệ" });
    console.log("đã qua token");
    // Kiểm tra blacklist
    const blacklisted = await BlacklistToken.findOne({ where: { token } });
    if (blacklisted)
      return res.status(401).json({ success: false, message: "Token đã bị hủy" });
    console.log("đã qua blacklist");
    // Verify token
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
    console.log("đã qua verify");
  } catch (err) {
    // Nếu token hết hạn
    if (err.name === "TokenExpiredError") {
      try {
        // Lấy refresh token từ header hoặc cookie
        const refreshToken =
          req.headers["x-refresh-token"] || req.cookies?.refreshToken;

        if (!refreshToken)
          return res.status(401).json({ success: false, message: "Thiếu refresh token" });

        // Kiểm tra refresh token
        const decodedRefresh = jwt.verify(refreshToken, JWT_REFRESH_SECRET);

        // Sinh token mới
        const newAccessToken = jwt.sign(
          { id: decodedRefresh.id, role: decodedRefresh.role },
          JWT_SECRET,
          { expiresIn: ACCESS_EXPIRES_IN }
        );

        // Gửi lại token mới cho client
        res.setHeader("x-access-token", newAccessToken);

        // Gắn user để request tiếp tục
        req.user = decodedRefresh;

        // ✅ Tiếp tục xử lý request (đã refresh xong)
        next();

      } catch (refreshErr) {
        return res.status(401).json({
          success: false,
          message: "Refresh token không hợp lệ hoặc đã hết hạn",
        });
      }
    } else {
      return res.status(401).json({ success: false, message: "Token không hợp lệ" });
    }
  }
};
