import express from 'express'
import City from '../models/city.model.js'
const router = express.Router();

//GET all city
router.get("/list", async (req, res) => {
  try {
    const cities = await City.findAll();
    res.json(cities);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


//POST add city
router.post("/add", async (req, res) => {
  try {
    const newCity = await City.create({ ...req.body });
    res.status(201).json(newCity);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

//PUT update city
router.put("/update/:id", async (req, res) => {
  try {
    const { id } = req.params;
    const [updated] = await City.update({ ...req.body }, { where: { id } });
    if (updated) {
      const updatedCity = await City.findOne({ where: { id } });
      res.status(200).json(updatedCity);
    } else {
      res.status(404).json({ message: "City not found" });
    }
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


//DELETE delete city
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