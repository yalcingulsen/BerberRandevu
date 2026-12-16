using BerberRandevu.Api.Data;
using BerberRandevu.Api.Servisler;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using System.Text.Json.Serialization;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;

var builder = WebApplication.CreateBuilder(args);

// Bağlantı dizesi depoda değil, user-secrets içinde duruyor
var baglantiDizesi = builder.Configuration.GetConnectionString("BerberDb")
    ?? throw new InvalidOperationException("BerberDb bağlantı dizesi bulunamadı. README'deki user-secrets adımına bakın.");

builder.Services.AddDbContext<BerberDbContext>(options =>
    options.UseSqlServer(baglantiDizesi));

// JWT: gelen isteklerdeki "Authorization: Bearer <token>" başlığını kontrol eder
builder.Services.AddSingleton<TokenServisi>();
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.MapInboundClaims = false;
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = TokenServisi.Yayinci,
            ValidateAudience = true,
            ValidAudience = TokenServisi.Hedef,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = TokenServisi.AnahtariOku(builder.Configuration),
            NameClaimType = "name",
            RoleClaimType = "role"
        };
    });
builder.Services.AddAuthorization();

// Flutter uygulaması Chrome'da çalışırken farklı bir adresten (localhost:xxxxx) istek atar.
// Tarayıcı buna izin versin diye CORS açıyoruz (sadece geliştirme ortamında kullanılıyor).
builder.Services.AddCors(options =>
{
    options.AddPolicy("Gelistirme", policy =>
        policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
});

// Enum'lar JSON'da sayı yerine yazı olarak okunup yazılsın: "durum": "Onaylandi"
builder.Services.AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter()));
builder.Services.AddEndpointsApiExplorer();

// Swagger'da sağ üstte "Authorize" düğmesi çıksın, token yapıştırınca
// Admin uç noktaları Swagger'dan da denenebilsin
builder.Services.AddSwaggerGen(c =>
{
    c.AddSecurityDefinition("bearer", new OpenApiSecurityScheme
    {
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        Description = "Giriş yapınca gelen token'ı buraya yapıştırın (başına Bearer yazmadan)."
    });
    c.AddSecurityRequirement(document => new OpenApiSecurityRequirement
    {
        [new OpenApiSecuritySchemeReference("bearer", document)] = []
    });
});

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
    app.UseCors("Gelistirme");
}

app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

// Hiç Admin yoksa user-secrets'taki şifreyle bir Admin oluştur
await AdminOlusturucu.CalistirAsync(app.Services);

app.Run();
