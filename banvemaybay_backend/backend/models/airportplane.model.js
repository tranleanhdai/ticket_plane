import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Airport from "./airport.model.js";
import Air from "./air.model.js";

const AirportPlane = sequelize.define("AirportPlane", {
  id:{
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  airport_id: {
    type: DataTypes.STRING,
  },
  air_id: {
    type: DataTypes.STRING,
  },
  quantity: {
    type: DataTypes.INTEGER,
    allowNull: false,
    defaultValue: 1,
  }
}, {
  tableName: "airport_plane",
  timestamps: false,
});

// Quan hệ nhiều-nhiều với bảng trung gian
Airport.hasMany(AirportPlane, {foreignKey: "airport_id"});
Air.hasMany(AirportPlane, {foreignKey: "air_id"});

// Một AirportPlane thuộc về 1 Airport và 1 Air
AirportPlane.belongsTo(Airport, { foreignKey: "airport_id" });
AirportPlane.belongsTo(Air, { foreignKey: "air_id" });

export default AirportPlane;
