import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Air from "./air.model.js";
const SeatAir = sequelize.define("Seat_air", {
    id: {
        type: DataTypes.INTEGER,
        primaryKey: true,
        autoIncrement: false
    },
    air_id: {
        type: DataTypes.STRING,
        allowNull: false
    },
    status: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    class: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    price: {
        type: DataTypes.INTEGER,
        allowNull: false
    }
},{
    tableName: "seat_air",
    timestamps: false
});
Air.hasMany(SeatAir, { foreignKey: "air_id" });
SeatAir.belongsTo(Air, { foreignKey: "air_id" });
export default SeatAir;
