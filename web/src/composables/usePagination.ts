import { ref, computed } from 'vue'

export interface PaginationOptions {
  page?: number
  pageSize?: number
  onPageChange?: (page: number) => void
  onPageSizeChange?: (pageSize: number) => void
}

export function usePagination(options: PaginationOptions = {}) {
  const page = ref(options.page || 1)
  const pageSize = ref(options.pageSize || 10)
  const total = ref(0)

  const totalPages = computed(() => Math.ceil(total.value / pageSize.value))

  function setTotal(newTotal: number) {
    total.value = newTotal
  }

  function setPage(newPage: number) {
    page.value = newPage
    options.onPageChange?.(newPage)
  }

  function setPageSize(newPageSize: number) {
    pageSize.value = newPageSize
    page.value = 1
    options.onPageSizeChange?.(newPageSize)
  }

  function reset() {
    page.value = 1
    total.value = 0
  }

  function nextPage() {
    if (page.value < totalPages.value) {
      setPage(page.value + 1)
    }
  }

  function prevPage() {
    if (page.value > 1) {
      setPage(page.value - 1)
    }
  }

  return {
    page,
    pageSize,
    total,
    totalPages,
    setTotal,
    setPage,
    setPageSize,
    reset,
    nextPage,
    prevPage
  }
}
