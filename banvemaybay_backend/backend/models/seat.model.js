

import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import SeatAir from "./seat_air.model.js";
import AirportPlane from "./airportplane.model.js";

const Seat = sequelize.define("Seat", {
  seat_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: false,
    allowNull: false,
  },
  airport_plane_id: {
    type: DataTypes.STRING,
    primaryKey: false,
    allowNull: false,
    autoIncrement: false,
  },
  status: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
}, {
  tableName: "seat",
  timestamps: false,
});

Seat.belongsTo(SeatAir, { foreignKey: "seat_id", targetKey: "id" });
SeatAir.hasMany(Seat, { foreignKey: "seat_id", sourceKey: "id" });
AirportPlane.hasMany(Seat, { foreignKey: "airport_plane_id" });
Seat.belongsTo(AirportPlane, { foreignKey: "airport_plane_id" });
export default Seat;
