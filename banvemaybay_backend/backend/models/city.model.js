import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";

const City = sequelize.define("City", {

id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false
  }
},
{
    tableName: "city",
    timestamps: false
});

export default City;
