import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Customer from "./customer.model.js";
const VerifyToken = sequelize.define("VerifyToken", {
    id: {
      type: DataTypes.STRING,
      autoIncrement: true,
      primaryKey: true
    },
  token: {
    type: DataTypes.STRING,
  },
  customer_id: {
    type: DataTypes.INTEGER,
  },
},{
    tableName: "verifytoken",
    timestamps: false
});
Customer.hasMany(VerifyToken, { foreignKey: 'customer_id' });
VerifyToken.belongsTo(Customer, { foreignKey: 'customer_id' });
export default VerifyToken;
