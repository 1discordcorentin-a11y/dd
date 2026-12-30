-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__cloud.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r4 = sqrt(r6)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r5 = D[10][3]
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r10) then
				r12 = 0
			end
			K[8] = r12
			if r11 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r2 = 0
			end
			K[12] = r2
			if r4 then
				r6 = rsq(r9)
				r5 = r6
			end
			r6 = r5
			if r10 then
				r5 = (r12 * D[8][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r10 then
				r5 = (r12 * D[9][1])
				K[14] = r5
			else
				K[14] = 0
			end
			if r11 then
				r5 = (r2 * D[8][2])
				r9 = r5
			else
				r9 = 0
			end
			K[9] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r8 + r7)
			K[16] = r5
			if r10 then
				r10 = (r12 * D[10][1])
				K[8] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[12] = r10
			end
			if (not r11) then
				K[16] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r4) then
				r6 = 0
			end
			K[19] = r6
			if r4 then
				r11 = (r6 * D[8][3])
				K[18] = r11
			else
				K[18] = 0
			end
			if r4 then
				r11 = (r6 * D[9][3])
				K[17] = r11
			else
				K[17] = 0
			end
			if r4 then
				r4 = (r6 * D[10][3])
				K[19] = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = (r3 + 0)
			r6 = fma(r4, 2.2857137991457588, 1)
			r11 = fma(r4, 2.2857137991457588, 1)
			r10 = (r3 >= 0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.070000000298023224)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.070000000298023224))
			r5 = (r3 + (-0.20000000298023224))
			r7 = fma(r2, (-1), 1)
			r8 = fma(r4, 2.2857137991457588, 1)
			r4 = fma(r2, (-1), 1)
			r13 = fma(r2, (-1), 1)
			r14 = (0.0 - r12)
			r15 = fma(r2, r14, r2)
			r14 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r2 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r16 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r10 = fma(r5, 0.42857160089778795, 1.2999999523162842)
			r17 = (r3 >= 0.20000000298023224)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, r15, r4)
			r6 = (r3 + (-0.40999999642372131))
			r4 = fma(r11, r15, r7)
			r7 = A.ScaleAttr[2]
			r11 = fma(r8, r15, r13)
			r8 = A.ScaleAttr[3]
			r13 = (r3 >= 0.40999999642372131)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r18)
			r19 = fma(r12, r13, r12)
			r13 = fma(r6, 0.18644070108195057, 1.3899999856948853)
			r12 = fma(r5, 0.42857160089778795, 1.2999999523162842)
			r20 = fma(r5, 0.42857160089778795, 1.2999999523162842)
			r5 = (0.0 - r15)
			r21 = fma(r18, r5, r18)
			r18 = fma(r14, r19, r4)
			r4 = A.ScaleAttr[4]
			r14 = fma(r2, r19, r17)
			r17 = fma(r16, r19, r11)
			r16 = fma(r6, 0.18644070108195057, 1.3899999856948853)
			r19 = fma(r6, 0.18644070108195057, 1.3899999856948853)
			r6 = (r1 + D[2][4])
			r1 = fma(r10, r21, r18)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r2 = fma(r12, r21, r14)
			r12 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r22 = (r6 * r6)
			r23 = (0.0 - r3)
			r24 = fma(r15, r23, r15)
			r23 = fma(r20, r21, r17)
			r20 = (r22 * 0)
			r22 = fma(r13, r24, r1)
			r13 = fma(r16, r24, r2)
			r16 = fma(r19, r24, r23)
			r24 = (r20 * 0.5)
			r23 = (r24 * (-1))
			r24 = fma(r3, 1.5, r22)
			r22 = (r20 * 0.5)
			r19 = (r22 * 0)
			r22 = fma(r3, 1.5, r13)
			r13 = (r20 * 0.5)
			r20 = (r13 * 0)
			r13 = (r9 * r24)
			r24 = fma(r6, r18, r20)
			r20 = fma(r6, r10, r23)
			r10 = (r22 * r7)
			r22 = fma(r3, 1.5, r16)
			r16 = fma(r6, r11, r19)
			K[20] = (r13 * D[3][2])
			r13 = fma(r24, r4, r12)
			K[15] = (r10 * D[3][3])
			r10 = fma(r20, r4, r14)
			r20 = (r22 * r8)
			r8 = fma(r16, r4, r5)
			r16 = (r13 * D[4][1])
			r5 = (r13 * D[6][1])
			K[7] = (r20 * D[3][4])
			r20 = (r13 * D[5][1])
			r13 = fma(r10, D[4][2], r16)
			r16 = fma(r10, D[6][2], r5)
			r5 = fma(r10, D[5][2], r20)
			r20 = fma(r8, D[4][3], r13)
			r13 = fma(r8, D[6][3], r16)
			r16 = fma(r8, D[5][3], r5)
			K[21] = (r20 + D[4][4])
			K[11] = (r13 + D[6][4])
			K[10] = (r16 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r8)
			r8 = (K[15] * r5)
			r5 = (r6 * K[8])
			r9 = (r6 * K[13])
			r10 = fma(r8, K[12], r5)
			r5 = (K[7] * r7)
			r7 = (r6 * K[14])
			r6 = fma(r8, K[9], r9)
			r9 = fma(r5, K[19], r10)
			r10 = fma(r8, K[16], r7)
			r7 = fma(r5, K[18], r6)
			r6 = fma(r5, K[17], r10)
			r5 = (K[21] + r7)
			r7 = (K[11] + r9)
			r9 = (K[10] + r6)
			r6 = (r5 * W[10][1])
			r10 = (r5 * W[8][1])
			r8 = (r5 * W[11][1])
			r11 = (r5 * W[9][1])
			r5 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[8][2], r10)
			r10 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[9][2], r11)
			r11 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[8][3], r6)
			r6 = fma(r7, W[11][3], r10)
			r10 = fma(r7, W[9][3], r8)
			r8 = (r11 + W[10][4])
			r11 = (r5 + W[8][4])
			r5 = (r6 + W[11][4])
			r6 = (r10 + W[9][4])
			r3 = r11
			r2 = r6
			r1 = r8
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

