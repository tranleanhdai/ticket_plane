import cron from "node-cron";
import Flight from "../models/flight.model.js";
import { Op } from "sequelize";

// Chạy mỗi phút: "*/1 * * * *"
cron.schedule("*/1 * * * *", async () => {
  try {
    const now = new Date();

    const updated = await Flight.update(
      { status: 1 },
      {
        where: {
          status: 0,
          time_flight: {
            [Op.lte]: now, // nhỏ hơn hoặc bằng thời điểm hiện tại
          },
        },
      }
    );

    if (updated[0] > 0) {
      console.log(`✅ Đã cập nhật ${updated[0]} chuyến bay sang status=1`);
    }
  } catch (error) {
    console.error("❌ Lỗi khi cập nhật trạng thái chuyến bay:", error);
  }
});
