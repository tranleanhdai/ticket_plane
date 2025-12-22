import express from "express";
import Ticket from "../models/ticket.model.js";
import Customer from "../models/customer.model.js";
import Flight from "../models/flight.model.js";
import Booking from "../models/booking.model.js";
import Airport from "../models/airport.model.js";
import AirportPlane from "../models/airportplane.model.js";
import Air from "../models/air.model.js";
import Brand from "../models/brand.model.js";

const router = express.Router();

// Lấy toàn bộ tickets (có join customer, flight, booking)
router.get("/list", async (req, res) => {
  try {
    const tickets = await Ticket.findAll({
      include: [Customer, Flight, Booking]
    });
    res.json(tickets);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});
//GET : Lấy ticket theo customerId
router.get("/list/:customerId", async (req, res) => {
  try {
    const { customerId } = req.params;

    const tickets = await Ticket.findAll({
      where: { customer_id: customerId },
      include: [
        {
          model: Customer,
          attributes: ["id", "name", "email", "avatar"],
        },
        {
          model: Booking,
          attributes: ["id", "booking_date", "total_price", "status"],
          include: [
            {
              model: Flight,
              attributes: ["id", "time_flight", "price", "status"],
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
                  attributes: ["id", "quantity"],
                  include: [
                    {
                      model: Air,
                      attributes: ["id", "name", "capacity"],
                      include: [
                        {
                          model: Brand,
                          attributes: ["id", "name"],
                        },
                      ],
                    },
                  ],
                },
              ],
            },
          ],
        },
      ],
      order: [["payment_date", "DESC"]],
    });

    res.json(tickets);
  } catch (error) {
    console.error("Error fetching tickets:", error);
    res.status(500).json({ error: error.message });
  }
});
// Lấy 1 ticket theo id
router.get("/:id", async (req, res) => {
  try {
    const ticket = await Ticket.findByPk(req.params.id, {
      include: [Customer, Flight, Booking]
    });
    if (!ticket) return res.status(404).json({ error: "Ticket not found" });
    res.json(ticket);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Thêm ticket
router.post("/add", async (req, res) => {
  try {
    const newTicket = await Ticket.create(req.body);
    res.status(201).json(newTicket);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Cập nhật ticket
router.put("/update/:id", async (req, res) => {
  try {
    const ticket = await Ticket.findByPk(req.params.id);
    if (!ticket) return res.status(404).json({ error: "Ticket not found" });

    await ticket.update(req.body);
    res.json(ticket);
  } catch (error) {
    res.status(400).json({ error: error.message });
  }
});

// Xóa ticket
router.delete("/delete/:id", async (req, res) => {
  try {
    const ticket = await Ticket.findByPk(req.params.id);
    if (!ticket) return res.status(404).json({ error: "Ticket not found" });

    await ticket.destroy();
    res.json({ message: "Ticket deleted" });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

export default router;
