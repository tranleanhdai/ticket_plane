import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Booking from "./booking.model.js";

const Payment = sequelize.define("payment", {
  id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  booking_id: {
    type: DataTypes.STRING,
    allowNull: false
  },
  total_price: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  method: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  status: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  payment_date: {
    type: DataTypes.DATE,
    allowNull: false
  }
}, {
  tableName: "payments",
  timestamps: false
});

// 🔗 Association
Booking.hasMany(Payment, { foreignKey: "booking_id" });
Payment.belongsTo(Booking, { foreignKey: "booking_id" });

export default Payment;
