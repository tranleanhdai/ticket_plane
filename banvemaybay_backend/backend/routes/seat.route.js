import express from 'express';
import Seat from '../models/seat.model.js';
import SeatAir from '../models/seat_air.model.js';

const router = express.Router();

//GET all seat
router.get('/list', async (req, res) => {
    try {
        const seats = await Seat.findAll();
        res.json(seats);
    } catch (error) {
        console.error("Error fetching seats:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

router.get("/airportplane/list/:airportplaneId", async (req, res) => {
  try {
    const { airportplaneId } = req.params;

    // Đếm số ghế Economy (class = 0)
    const economyCount = await Seat.count({
      where: { airport_plane_id: airportplaneId },
      include: [
        {
          model: SeatAir,
          where: { class: 0 },
          required: true, // bắt buộc join
        },
      ],
    });

    // Đếm số ghế Business (class = 1)
    const businessCount = await Seat.count({
      where: { airport_plane_id: airportplaneId },
      include: [
        {
          model: SeatAir,
          where: { class: 1 },
          required: true,
        },
      ],
    });

    const economyCountAvailable = await Seat.count({
      where: { airport_plane_id: airportplaneId },
      include: [
        {
          model: SeatAir,
          where: { class: 0 ,status: 0},
          required: true, // bắt buộc join
        },
      ],
    });

    // Đếm số ghế Business (class = 1)
    const businessCountAvailable = await Seat.count({
      where: { airport_plane_id: airportplaneId },
      include: [
        {
          model: SeatAir,
          where: { class: 1 ,status: 0},
          required: true,
        },
      ],
    });
    console.log("Economy Count:", economyCount);
    console.log("Business Count:", businessCount);
    res.json({ economyCount, businessCount });
  } catch (error) {
    console.error("Error fetching seats:", error);
    res.status(500).json({ error: "Internal server error" });
  }
});

router.put("/airportplane/update/:airportplaneId", async (req, res) => {
  try{

  }catch (error) {
    
  }
})

//POST add seat
router.post('/add', async (req, res) => {
    try {
        const newSeat = await Seat.create(req.body);
        res.status(201).json(newSeat);
    } catch (error) {
        console.error("Error adding seat:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

//PUT update seat
router.put('/update/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const [updated] = await Seat.update(req.body, {
            where: { id }
        });
        if (updated) {
            const updatedSeat = await Seat.findByPk(id);
            res.status(200).json(updatedSeat);
        } else {
            res.status(404).json({ error: "Seat not found" });
        }
    } catch (error) {
        console.error("Error updating seat:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

//DELETE
router.delete('/delete/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const deleted = await Seat.destroy({
            where: { id }
        });
        if (deleted) {
            res.status(204).send();
        } else {
            res.status(404).json({ error: "Seat not found" });
        }
    } catch (error) {
        console.error("Error deleting seat:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

export default router;