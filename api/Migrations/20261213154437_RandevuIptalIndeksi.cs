using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace BerberRandevu.Api.Migrations
{
    /// <inheritdoc />
    public partial class RandevuIptalIndeksi : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Randevular_BerberId_Tarih_BaslangicSaati",
                table: "Randevular");

            migrationBuilder.CreateIndex(
                name: "IX_Randevular_BerberId_Tarih_BaslangicSaati",
                table: "Randevular",
                columns: new[] { "BerberId", "Tarih", "BaslangicSaati" },
                unique: true,
                filter: "[Durum] <> 'Iptal'");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Randevular_BerberId_Tarih_BaslangicSaati",
                table: "Randevular");

            migrationBuilder.CreateIndex(
                name: "IX_Randevular_BerberId_Tarih_BaslangicSaati",
                table: "Randevular",
                columns: new[] { "BerberId", "Tarih", "BaslangicSaati" },
                unique: true);
        }
    }
}
