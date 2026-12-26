using SmartBook.API.DTOs;
using SmartBook.API.Data;
using SmartBook.API.Models;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using SmartBook.API.Models.Enums;

namespace SmartBook.API.Repositories
{
    public class FinancialReportsRepository : IFinancialReportsRepository
    {
        private readonly SmartBookDbContext _context;

        public FinancialReportsRepository(SmartBookDbContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<TrialBalanceDTO>> GetTrialBalanceAsync(DateTime targetDate)
        {
            return await _context.Accounts
                .Select(a => new
                {
                    a.AccountCode,
                    a.AccountNameAr,
                    Debit = a.JournalDetails.Where(jd => jd.Entry.EntryDate <= targetDate).Sum(jd => jd.Debit ?? 0),
                    Credit = a.JournalDetails.Where(jd => jd.Entry.EntryDate <= targetDate).Sum(jd => jd.Credit ?? 0)
                })
                .Where(x => x.Debit != 0 || x.Credit != 0)
                .Select(x => new TrialBalanceDTO
                {
                    AccountCode = x.AccountCode,
                    AccountName = x.AccountNameAr,
                    TotalDebit = x.Debit,
                    TotalCredit = x.Credit,
                    BalanceDebit = x.Debit > x.Credit ? (x.Debit - x.Credit) : 0,
                    BalanceCredit = x.Credit > x.Debit ? (x.Credit - x.Debit) : 0
                })
                .ToListAsync();
        }

        public async Task<IEnumerable<AdjustmentEntryDto>> GetAdjustmentsAsync(DateTime date)
        {
            return await _context.Adjustments
                .Where(a => a.Date.Month == date.Month && a.Date.Year == date.Year)
                .Select(a => new AdjustmentEntryDto
                {
                    Id = a.Id,
                    Description = a.Description,
                    Amount = a.Amount,
                    Date = a.Date,
                    Type = a.Type
                })
                .ToListAsync();
        }

        public async Task SaveAdjustmentAsync(AdjustmentEntryDto dto)
        {
            var entry = new AdjustmentEntry
            {
                Id = string.IsNullOrEmpty(dto.Id) ? Guid.NewGuid().ToString() : dto.Id,
                Description = dto.Description,
                Amount = dto.Amount,
                Date = dto.Date,
                Type = dto.Type,
                CreatedAt = DateTime.UtcNow
            };

            _context.Adjustments.Add(entry);
            await _context.SaveChangesAsync();
        }

        public async Task<IncomeStatementResponseDto> GetIncomeStatementAsync(DateTime fromDate, DateTime toDate)
        {
            var journalEntries = await _context.JournalEntries
                .Include(je => je.JournalDetails)
                    .ThenInclude(jd => jd.Account)
                .Where(je => je.EntryDate >= fromDate && je.EntryDate <= toDate)
                .ToListAsync();

            var dto = new IncomeStatementResponseDto();
            var allDetails = journalEntries.SelectMany(je => je.JournalDetails);

            var groupedData = allDetails
                .GroupBy(jd => new { jd.Account.AccountNameAr, jd.Account.AccountType })
                .Select(g => new
                {
                    g.Key.AccountNameAr,
                    g.Key.AccountType,
                    TotalAmount = g.Sum(x => (x.Debit ?? 0) - (x.Credit ?? 0))
                })
                .ToList();

            foreach (var item in groupedData)
            {
                var dtoItem = new IncomeStatementItemDto
                {
                    AccountName = item.AccountNameAr,
                    Amount = Math.Abs((double)item.TotalAmount)
                };

                switch (item.AccountType)
                {
                    case AccountType.Revenue: dto.Revenues.Add(dtoItem); break;
                    case AccountType.CostOfSales: dto.CostOfSales.Add(dtoItem); break;
                    case AccountType.Expense: dto.Expenses.Add(dtoItem); break;
                    case AccountType.OtherRevenue: dto.OtherRevenues.Add(dtoItem); break;
                    case AccountType.OtherExpense: dto.OtherExpenses.Add(dtoItem); break;
                }
            }
            return dto;
        }

        public async Task<List<LedgerTransactionDto>> GetAccountLedgerAsync(
            int accountId,
            DateTime? from = null,
            DateTime? to = null)
        {
            DateTime? startDate = from?.Date;
            DateTime? endExclusive = to?.Date.AddDays(1);

            // 1. رصيد افتتاحي للحركات السابقة لتاريخ البداية فقط (عند تحديد from)
            decimal openingBalance = 0m;
            if (startDate.HasValue)
            {
                openingBalance = await _context.JournalDetails
                    .Where(d => d.AccountId == accountId
                             && d.Entry != null
                             && d.Entry.EntryDate.HasValue
                             && d.Entry.EntryDate.Value < startDate.Value)
                    .SumAsync(d => (d.Debit ?? 0m) - (d.Credit ?? 0m));
            }

            // 2. جلب سطور الحساب ضمن الفترة الاختيارية مرتبة زمنياً ثم حسب رقم القيد
            var query = _context.JournalDetails
                .AsNoTracking()
                .Where(d => d.AccountId == accountId
                         && d.EntryId.HasValue
                         && d.Entry != null
                         && d.Entry.EntryDate.HasValue);

            if (startDate.HasValue)
                query = query.Where(d => d.Entry!.EntryDate!.Value >= startDate.Value);

            if (endExclusive.HasValue)
                query = query.Where(d => d.Entry!.EntryDate!.Value < endExclusive.Value);

            var details = await query
                .OrderBy(d => d.Entry!.EntryDate!.Value)
                .ThenBy(d => d.EntryId!.Value)
                .Select(d => new
                {
                    EntryId = d.EntryId!.Value,
                    Date = d.Entry!.EntryDate!.Value,
                    Description = d.Entry.Description ?? string.Empty,
                    Debit = d.Debit ?? 0m,
                    Credit = d.Credit ?? 0m
                })
                .ToListAsync();

            if (details.Count == 0)
                return new List<LedgerTransactionDto>();

            // 3. جلب أسماء الحسابات المقابلة لنفس القيود في استعلام واحد
            var entryIds = details.Select(x => x.EntryId).Distinct().ToList();

            var contraRows = await _context.JournalDetails
                .AsNoTracking()
                .Where(d => d.EntryId.HasValue
                         && entryIds.Contains(d.EntryId.Value)
                         && d.AccountId != accountId
                         && d.Account != null)
                .Select(d => new
                {
                    EntryId = d.EntryId!.Value,
                    AccountName = d.Account!.AccountNameAr
                })
                .ToListAsync();

            var contraMap = contraRows
                .GroupBy(x => x.EntryId)
                .ToDictionary(
                    g => g.Key,
                    g => string.Join("، ", g.Select(x => x.AccountName)
                                            .Where(name => !string.IsNullOrWhiteSpace(name))
                                            .Distinct())
                );

            // 4. بناء القائمة وحساب الرصيد التراكمي
            decimal runningBalance = openingBalance;
            var result = new List<LedgerTransactionDto>(details.Count);

            foreach (var item in details)
            {
                runningBalance += item.Debit - item.Credit;
                contraMap.TryGetValue(item.EntryId, out var contraName);

                result.Add(new LedgerTransactionDto
                {
                    EntryId = item.EntryId,
                    Date = item.Date,
                    Description = item.Description,
                    ContraAccountName = string.IsNullOrWhiteSpace(contraName) ? null : contraName,
                    Debit = item.Debit,
                    Credit = item.Credit,
                    RunningBalance = runningBalance
                });
            }

            return result;
        }

        public async Task<IEnumerable<AccountDTO>> GetAllAccountsAsync()
        {
            return await _context.Accounts.Select(a => new AccountDTO
            {
                AccountId = a.AccountId,
                AccountNameAr = a.AccountNameAr,
                AccountCode = a.AccountCode,
                AccountType = (int)a.AccountType,
                CurrentBalance = (int)a.JournalDetails.Sum(j => j.Debit - j.Credit)
            }).ToListAsync();
        }
    }
}