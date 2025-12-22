import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Brand from "./brand.model.js";

const Air = sequelize.define("Air", {
  id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },name: { type: DataTypes.STRING, allowNull: false },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  },
  brand_id: {
    type: DataTypes.STRING,
    allowNull: false
  },
  capacity: {
    type: DataTypes.INTEGER,
    allowNull: false
  },
}, {
  tableName: "air",
  timestamps: false
});
Brand.hasMany(Air, { foreignKey: "brand_id"});
Air.belongsTo(Brand, { foreignKey: "brand_id"});
export default Air;
