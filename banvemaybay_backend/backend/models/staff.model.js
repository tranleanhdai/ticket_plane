import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Customer from "./customer.model.js";
import Airport from "./airport.model.js";
const Staff = sequelize.define("Staff", {
    customer_id: {
      type: DataTypes.STRING,
      primaryKey: true
    },
  airport_id: {
    type: DataTypes.STRING,
    primaryKey: true,
    field: "airport_id"
  },
},{
    tableName: "staff",
    timestamps: false
});
Customer.hasOne(Staff, { foreignKey: 'customer_id' });
Staff.belongsTo(Customer, { foreignKey: 'customer_id' });
Airport.hasMany(Staff, { foreignKey: 'airport_id' });
Staff.belongsTo(Airport, { foreignKey: 'airport_id' });
export default Staff;
