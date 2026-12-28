import { useMutation, useQuery } from '@tanstack/react-query'
import { QUERY_KEYS } from '~/lib/constants'
import { getQueryParams } from '~/lib/get-param'
import { fetchClient } from '~/lib/transport'

// ---- Queries ----

const getPropertyBookings = async (
	clientId: string,
	propertyId: string,
	props: FetchMultipleDataInputParams<FetchBookingFilter>,
) => {
	try {
		const params = getQueryParams<FetchBookingFilter>(props)
		const response = await fetchClient<
			ApiResponse<FetchMultipleDataResponse<Booking>>
		>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings?${params.toString()}`,
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useGetPropertyBookings = (
	clientId: string,
	propertyId: string,
	query: FetchMultipleDataInputParams<FetchBookingFilter>,
) =>
	useQuery({
		queryKey: [QUERY_KEYS.BOOKINGS, clientId, propertyId, query],
		queryFn: () => getPropertyBookings(clientId, propertyId, query),
		enabled: !!clientId && !!propertyId,
	})

const getTenantBookings = async (
	clientId: string,
	propertyId: string,
	tenantId: string,
	props: FetchMultipleDataInputParams<FetchBookingFilter>,
) => {
	try {
		const params = getQueryParams<FetchBookingFilter>(props)
		const response = await fetchClient<
			ApiResponse<FetchMultipleDataResponse<Booking>>
		>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/tenants/${tenantId}/bookings?${params.toString()}`,
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useGetTenantBookings = (
	clientId: string,
	propertyId: string,
	tenantId: string,
	query: FetchMultipleDataInputParams<FetchBookingFilter>,
) =>
	useQuery({
		queryKey: [QUERY_KEYS.BOOKINGS, clientId, propertyId, tenantId, query],
		queryFn: () => getTenantBookings(clientId, propertyId, tenantId, query),
		enabled: !!clientId && !!propertyId && !!tenantId,
	})

const getBooking = async (
	clientId: string,
	propertyId: string,
	bookingId: string,
) => {
	try {
		const response = await fetchClient<ApiResponse<Booking>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}?populate=Tenant,Unit,Property,Invoice,Invoice.LineItems,Invoice.Payments,ConfirmedBy,ConfirmedBy.User,CheckedInBy,CheckedInBy.User,CheckedOutBy,CheckedOutBy.User,CanceledBy,CanceledBy.User,CreatedByClientUser,CreatedByClientUser.User`,
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useGetBooking = (
	clientId: string,
	propertyId: string,
	bookingId: string,
	initialData?: Booking,
) =>
	useQuery({
		queryKey: [QUERY_KEYS.BOOKINGS, clientId, propertyId, bookingId],
		queryFn: () => getBooking(clientId, propertyId, bookingId),
		enabled: !!clientId && !!propertyId && !!bookingId,
		initialData,
	})

const getUnitAvailability = async (
	clientId: string,
	propertyId: string,
	unitId: string,
	from: Date,
	to: Date,
	excludeLeaseId?: string,
) => {
	try {
		const params = new URLSearchParams({
			from: from.toISOString(),
			to: to.toISOString(),
		})
		if (excludeLeaseId) params.set('exclude_lease_id', excludeLeaseId)

		const response = await fetchClient<ApiResponse<UnitAvailability>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/units/${unitId}/availability?${params.toString()}`,
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useGetUnitAvailability = (
	clientId: string,
	propertyId: string,
	unitId: string,
	from: Date,
	to: Date,
	excludeLeaseId?: string,
) =>
	useQuery({
		queryKey: [
			QUERY_KEYS.DATE_BLOCKS,
			clientId,
			propertyId,
			unitId,
			from.toISOString(),
			to.toISOString(),
			// Without this a renewal and a plain view of the same unit would
			// share a cache entry and show each other's answer.
			excludeLeaseId ?? null,
		],
		queryFn: () =>
			getUnitAvailability(
				clientId,
				propertyId,
				unitId,
				from,
				to,
				excludeLeaseId,
			),
		enabled: !!clientId && !!propertyId && !!unitId,
	})

// ---- Mutations ----

export interface CreateBookingInput {
	clientId: string
	propertyId: string
	unit_id: string
	check_in_date: string
	check_out_date: string
	rate: number
	currency: string
	notes?: string
	guest_first_name: string
	guest_last_name: string
	guest_phone: string
	guest_email?: string
	guest_id_number?: string
	guest_gender: 'MALE' | 'FEMALE'
}

const createBooking = async ({
	clientId,
	propertyId,
	...body
}: CreateBookingInput) => {
	try {
		const response = await fetchClient<ApiResponse<Booking>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings`,
			{ method: 'POST', body: JSON.stringify(body) },
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useCreateBooking = () => useMutation({ mutationFn: createBooking })

const confirmBooking = async ({
	clientId,
	propertyId,
	bookingId,
}: {
	clientId: string
	propertyId: string
	bookingId: string
}) => {
	try {
		const response = await fetchClient<ApiResponse<Booking>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}/confirm`,
			{ method: 'PATCH' },
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useConfirmBooking = () =>
	useMutation({ mutationFn: confirmBooking })

const checkInBooking = async ({
	clientId,
	propertyId,
	bookingId,
}: {
	clientId: string
	propertyId: string
	bookingId: string
}) => {
	try {
		await fetchClient(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}/check-in`,
			{ method: 'PATCH' },
		)
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useCheckInBooking = () =>
	useMutation({ mutationFn: checkInBooking })

const completeBooking = async ({
	clientId,
	propertyId,
	bookingId,
}: {
	clientId: string
	propertyId: string
	bookingId: string
}) => {
	try {
		await fetchClient(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}/complete`,
			{ method: 'PATCH' },
		)
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useCompleteBooking = () =>
	useMutation({ mutationFn: completeBooking })

export interface CancelBookingInput {
	clientId: string
	propertyId: string
	bookingId: string
	reason: string
}

const cancelBooking = async ({
	clientId,
	propertyId,
	bookingId,
	reason,
}: CancelBookingInput) => {
	try {
		await fetchClient(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}/cancel`,
			{ method: 'PATCH', body: JSON.stringify({ reason }) },
		)
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useCancelBooking = () => useMutation({ mutationFn: cancelBooking })

const updateBooking = async ({
	clientId,
	propertyId,
	bookingId,
	data,
}: {
	clientId: string
	propertyId: string
	bookingId: string
	data: Partial<CreateBookingInput>
}) => {
	try {
		const response = await fetchClient<ApiResponse<Booking>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/bookings/${bookingId}`,
			{ method: 'PATCH', body: JSON.stringify(data) },
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useUpdateBooking = () => useMutation({ mutationFn: updateBooking })

export interface CreateDateBlockInput {
	clientId: string
	propertyId: string
	unitId: string
	start_date: string
	end_date: string
	block_type: 'MAINTENANCE' | 'PERSONAL' | 'OTHER'
	reason?: string
}

const createDateBlock = async ({
	clientId,
	propertyId,
	unitId,
	...body
}: CreateDateBlockInput) => {
	try {
		const response = await fetchClient<ApiResponse<UnitDateBlock>>(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/units/${unitId}/date-blocks`,
			{ method: 'POST', body: JSON.stringify(body) },
		)
		return response.parsedBody.data
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useCreateDateBlock = () =>
	useMutation({ mutationFn: createDateBlock })

const deleteDateBlock = async ({
	clientId,
	propertyId,
	unitId,
	blockId,
}: {
	clientId: string
	propertyId: string
	unitId: string
	blockId: string
}) => {
	try {
		await fetchClient(
			`/v1/admin/clients/${clientId}/properties/${propertyId}/units/${unitId}/date-blocks/${blockId}`,
			{
				method: 'DELETE',
			},
		)
	} catch (error: unknown) {
		if (error instanceof Response) {
			const response = await error.json()
			throw new Error(response.errors?.message || 'Unknown error')
		}
		if (error instanceof Error) throw error
	}
}

export const useDeleteDateBlock = () =>
	useMutation({ mutationFn: deleteDateBlock })
