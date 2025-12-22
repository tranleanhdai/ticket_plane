// models/blacklistToken.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";

const BlacklistToken = sequelize.define("BlacklistToken", {
  id: {
    type: DataTypes.STRING,
    primaryKey: true,    
  },
  token: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
  },
  expireAt: { // hoặc expiredAt nếu m đổi lại trong DB
    type: DataTypes.DATE,
    allowNull: false,
  },
}, {
  tableName: "blacklist_tokens",
  timestamps: false,
});

export default BlacklistToken;
