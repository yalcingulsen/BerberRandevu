using BerberRandevu.Api.Data;
using BerberRandevu.Api.Dtos;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace BerberRandevu.Api.Controllers;

// Sadece Admin rolündeki kullanıcılar girebilir.
// Müşteri token'ıyla gelinirse 403, token yoksa 401 döner.
[ApiController]
[Route("api/[controller]")]
[Authorize(Roles = "Admin")]
public class KullanicilarController : ControllerBase
{
    private readonly BerberDbContext _db;

    public KullanicilarController(BerberDbContext db)
    {
        _db = db;
    }

    [HttpGet]
    public async Task<ActionResult<List<KullaniciDto>>> GetAll()
    {
        var kullanicilar = await _db.Kullanicilar.OrderBy(k => k.Id).ToListAsync();
        return Ok(kullanicilar.Select(AuthController.DtoyaCevir));
    }
}
