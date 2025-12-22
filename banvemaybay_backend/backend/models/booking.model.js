import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Customer from "./customer.model.js";
import Flight from "./flight.model.js";

const Booking = sequelize.define("Booking", {
    id: {
        type: DataTypes.STRING,
        primaryKey: true,
        autoIncrement: false
    },
    customer_id: {
        type: DataTypes.STRING,
        allowNull: false
    },
    booking_date: {
        type: DataTypes.DATE,
        allowNull: false
    },
    total_price: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    status: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    flight_id:{
        type : DataTypes.STRING,
        allowNull:true,
    }
},{
    tableName: "booking",
    timestamps: false
});

Customer.hasMany(Booking, { foreignKey: "customer_id" });
Booking.belongsTo(Customer, { foreignKey: "customer_id" });

Flight.hasMany(Booking,{foreignKey:"flight_id"});
Booking.belongsTo(Flight,{foreignKey:"flight_id"});
export default Booking;