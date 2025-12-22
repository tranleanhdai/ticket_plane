import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";

const Customer = sequelize.define("Customer", {
  id: {
    type: DataTypes.STRING,
    autoIncrement: false,
    primaryKey: true
  },
  name: { type: DataTypes.STRING, allowNull: false },
  email: { type: DataTypes.STRING, allowNull: false, unique: true },
  sex: { type: DataTypes.INTEGER },
  username: { type: DataTypes.STRING, allowNull: false, unique: true },
  password: { type: DataTypes.STRING, allowNull: false },
  role: { type: DataTypes.INTEGER, defaultValue: 1 },
  isVerifyed: { type: DataTypes.BOOLEAN, defaultValue: false },
  dob :{type : DataTypes.DATEONLY},
  avatar:{type: DataTypes.STRING, defaultValue:null},
  avatar_public_id :{type: DataTypes.STRING,allowNull:true},
}, {
  tableName: "customer",
  timestamps: false
});

export default Customer;
