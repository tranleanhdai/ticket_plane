import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Customer from "./customer.model.js";
import Flight from "./flight.model.js";
import Booking from "./booking.model.js";

const Ticket = sequelize.define("ticket", {
  id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  flight_date: {
    type: DataTypes.DATE,
    allowNull: false
  },
  payment_date: {
    type: DataTypes.DATE,
    allowNull: false
  },
  customer_id: {
    type: DataTypes.STRING,
    allowNull: false
  },
  customer_name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  flight_id: {
    type: DataTypes.STRING,
    allowNull: false
  },
  booking_id: {
    type: DataTypes.STRING,
    allowNull: false
  }
}, {
  tableName: "ticket",
  timestamps: false
});

// 🔗 Associations (khóa ngoại)
Customer.hasMany(Ticket, { foreignKey: "customer_id" });
Ticket.belongsTo(Customer, { foreignKey: "customer_id" });

Flight.hasMany(Ticket, { foreignKey: "flight_id" });
Ticket.belongsTo(Flight, { foreignKey: "flight_id" });

Booking.hasMany(Ticket, { foreignKey: "booking_id" });
Ticket.belongsTo(Booking, { foreignKey: "booking_id" });

export default Ticket;
