import express from 'express';
import Booking from '../models/booking.model.js';
import Customer from '../models/customer.model.js';
import Flight from '../models/flight.model.js';
import Airport from '../models/airport.model.js';
import AirportPlane from '../models/airportplane.model.js';
import Air from '../models/air.model.js';
import DetailBooking from '../models/detail_booking.model.js';
import Seat from '../models/seat.model.js';
import SeatAir from '../models/seat_air.model.js';

const router = express.Router();

//GET all booking
router.get("/list", async (req, res) => {
    try {
        const bookings = await Booking.findAll({
            include: [
                {
                    model: Customer,
                    attributes: ["id", "name", "email"],
                },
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
                            attributes: ["id"],
                            include: [
                                {
                                    model: Air,
                                    attributes: ["id", "name", "capacity"],
                                },
                            ],
                        },
                    ],
                },
            ],
        });

        // Format response nếu cần
        const formattedBookings = bookings.map((booking) => {
            return {
                id: booking.id,
                booking_date: booking.booking_date,
                total_price: booking.total_price,
                status: booking.status,
                customer: {
                    id: booking.Customer.id,
                    name: booking.Customer.name,
                    email: booking.Customer.email,
                },
                flight: booking.Flight
                    ? {
                        id: booking.Flight.id,
                        time_flight: booking.Flight.time_flight,
                        price: booking.Flight.price,
                        status: booking.Flight.status,
                        startAirport: {
                            id: booking.Flight.startAirport.id,
                            name: booking.Flight.startAirport.name,
                        },
                        endAirport: {
                            id: booking.Flight.endAirport.id,
                            name: booking.Flight.endAirport.name,
                        },
                        airportPlane: booking.Flight.airportPlane
                            ? {
                                id: booking.Flight.airportPlane.id,
                                air: booking.Flight.airportPlane.Air
                                    ? {
                                        id: booking.Flight.airportPlane.Air.id,
                                        name: booking.Flight.airportPlane.Air.name,
                                        capacity: booking.Flight.airportPlane.Air.capacity,
                                    }
                                    : null,
                            }
                            : null,
                    }
                    : null,
            };
        });

        res.json(formattedBookings);
    } catch (error) {
        console.error("Error fetching bookings:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

//POST add booking
router.post('/add', async (req, res) => {
    try {
        const newBooking = await Booking.create(req.body);
        res.status(201).json(newBooking);
    } catch (error) {
        console.error("Error adding booking:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

//PUT update booking
router.put('/update/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const [updated] = await Booking.update(req.body, {
            where: { id }
        });
        if (updated) {
            const updatedBooking = await Booking.findByPk(id);
            res.status(200).json(updatedBooking);
        } else {
            res.status(404).json({ error: "Booking not found" });
        }
    } catch (error) {
        console.error("Error updating booking:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

//DELETE
router.delete('/delete/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const deleted = await Booking.destroy({
            where: { id }
        });
        if (deleted) {
            res.status(204).send();
        } else {
            res.status(404).json({ error: "Booking not found" });
        }
    } catch (error) {
        console.error("Error deleting booking:", error);
        res.status(500).json({ error: "Internal server error" });
    }
});

router.get("/:bookingId", async (req, res) => {
    try {
        const { bookingId } = req.params;
        const details = await DetailBooking.findAll({
            where: { booking_id: bookingId },
            include: [
                {
                    model: Seat,
                    attributes: ["seat_id"],
                    include: [
                        {
                            model: SeatAir,
                            attributes: ["id","class"],
                        }
                    ]
                }
            ]
        });

        res.json(details);
    } catch (err) {
        console.error("Error fetching detail booking:", err);
        res.status(500).json({ error: err.message });
    }
});
export default router;