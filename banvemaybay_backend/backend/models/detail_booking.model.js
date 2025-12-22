import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Booking from "./booking.model.js";
import Seat from "./seat.model.js";

const DetailBooking = sequelize.define("detail_booking", {
  booking_id: {
    type: DataTypes.STRING,
    primaryKey: true,
    references: {
      model: Booking,
      key: "id"
    }
  },
  seat_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    references: {
      model: Seat,
      key: "id"
    }
  },
  price: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
  customer_name:{
    type:DataTypes.STRING,
    allowNull:true,
  },
  dob : {
    type:DataTypes.DATE,
    allowNull:true,
  },
  sex:{
    type:DataTypes.INTEGER,
    allowNull:true,
  }
}, {
  tableName: "detail_booking",
  timestamps: false
});

// Associations
Booking.belongsToMany(Seat, { through: DetailBooking, foreignKey: "booking_id" });
Seat.belongsToMany(Booking, { through: DetailBooking, foreignKey: "seat_id" });

DetailBooking.belongsTo(Booking, { foreignKey: "booking_id" });
DetailBooking.belongsTo(Seat, { foreignKey: "seat_id" });

export default DetailBooking;
