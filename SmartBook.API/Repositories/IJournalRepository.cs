using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using SmartBook.API.DTOs;

namespace SmartBook.API.Repositories
{
    public interface IJournalRepository
    {
        // 1. إنشاء قيد (يتضمن BusinessModule داخل CreateJournalEntryDto)
        Task<bool> CreateJournalEntryAsync(CreateJournalEntryDto dto);

        // 2. جلب القيود (الكل إذا كان businessModule فارغاً/null، أو حسب النشاط)
        Task<IEnumerable<JournalEntryResponseDto>> GetAllJournalEntriesAsync(string? businessModule = null);

        // 3. حذف قيد (حسب ID)
        Task<bool> DeleteJournalEntryAsync(int entryId);

        // 4. تعديل قيد
        Task<bool> UpdateJournalEntryAsync(int entryId, CreateJournalEntryDto dto);

        // 5. جلب دفتر الأستاذ
        Task<LedgerResultDto> GetAccountLedgerAsync(int accountId, DateTime from, DateTime to);
    }
}