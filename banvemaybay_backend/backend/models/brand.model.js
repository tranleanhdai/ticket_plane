import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";

const Brand = sequelize.define("Brand", {
  id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  name: { type: DataTypes.STRING, allowNull: false },
  imageurl: { type: DataTypes.STRING, allowNull: false },
}, {
  tableName: "brand",
  timestamps: false
});

export default Brand;
