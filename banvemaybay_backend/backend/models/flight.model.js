import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Airport from "./airport.model.js";
import Air from "./air.model.js";
import AirportPlane from "./airportplane.model.js";

const Flight = sequelize.define(
  "Flight",
  {
    id: {
      type: DataTypes.STRING,
      primaryKey: true,
      autoIncrement: false,
    },
    time_flight: {
      type: DataTypes.DATE,
      allowNull: false,
      timezone: true, 
    },
    price: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    status: {
      type: DataTypes.INTEGER,
      allowNull: false,
    },
    air_id: {
      type: DataTypes.STRING,
      allowNull: false,
    },
    start_airport_id: {
      type: DataTypes.STRING,
      allowNull: false,
    },
    end_airport_id: {
      type: DataTypes.STRING,
      allowNull: false,
    },
  },
  {
    tableName: "flight",
    timestamps: false,
  }
);

// 🧩 Quan hệ với alias để Sequelize phân biệt 2 cột Airport
Flight.belongsTo(Airport, {
  foreignKey: "start_airport_id",
  as: "startAirport",
});

Flight.belongsTo(Airport, {
  foreignKey: "end_airport_id",
  as: "endAirport",
});

// Quan hệ với bảng Air (máy bay)
Flight.belongsTo(AirportPlane, {
  foreignKey: "air_id",
  as: "airportPlane",
});

// (Tùy chọn) Định nghĩa ngược lại để có thể gọi từ Airport hoặc Air
Airport.hasMany(Flight, {
  foreignKey: "start_airport_id",
  as: "departingFlights",
});
Airport.hasMany(Flight, {
  foreignKey: "end_airport_id",
  as: "arrivingFlights",
});
AirportPlane.hasMany(Flight, {
  foreignKey: "air_id",
  as: "flights",
});

export default Flight;
