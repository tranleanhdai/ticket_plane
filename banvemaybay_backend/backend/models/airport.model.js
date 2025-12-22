import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import City from "./city.model.js";

const Airport = sequelize.define("Airport", {
  id: {
    type: DataTypes.STRING,
    primaryKey: true,
    autoIncrement: false
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  city_id:{
    type: DataTypes.STRING,
    allowNull: false
  }
},{
    tableName:"airport",
    timestamps: false
});

// Định nghĩa quan hệ
City.hasMany(Airport, { foreignKey: "city_id" });
Airport.belongsTo(City, { foreignKey: "city_id" });

export default Airport;


