import { Sequelize } from "sequelize";

const sequelize = new Sequelize("ticket", "sa", "15092004", {
  host: "LAPTOP-KAKA43LR",   // giống "server" trong tedious
  dialect: "mssql",
  dialectOptions: {
    options: {
      instanceName: "MSSQLSERVER02", // giống tedious instanceName
      encrypt: false,                // không bắt buộc SSL
      trustServerCertificate: true   // chấp nhận self-signed certificate
    }
  }
});

export default sequelize;
