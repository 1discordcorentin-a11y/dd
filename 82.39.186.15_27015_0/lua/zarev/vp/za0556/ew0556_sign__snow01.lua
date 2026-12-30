-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__snow01.lua
local H = ...
local abs = H.abs
local band = H.band
local bor = H.bor
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local imul = H.imul
local lshift = H.lshift
local mn = H.mn
local mx = H.mx
local rshift = H.rshift
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local touint = H.touint
local trunc = H.trunc
local u32 = H.u32
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = (r1 + 5)
			r5 = A.ScaleAttr[1]
			r6 = (r4 * 1)
			r7 = fma(r2, 0.10000000000000001, r6)
			r6 = (r7 * 6.28318548)
			r2 = floor(r7)
			r8 = cos(r6)
			r6 = (0.0 - r2)
			r2 = (r7 + r6)
			r6 = fma(r8, 0.5, 0.5)
			r8 = (r2 >= 0.5)
			r7 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, (-0.5), 1.0)
			r2 = mn(0.0, r4)
			r9 = fma(r6, (-0.5), 1.0)
			r6 = fma(r7, (-0.5), 0.5)
			r7 = (r9 * 1)
			r9 = abs(r8)
			r8 = (r9 + (-0.0))
			r9 = (0.0 - r6)
			r6 = (r9 + 1.0)
			r9 = fma(0, r8, r7)
			r8 = (r2 + (-0.0))
			r2 = clamp(r8, 0.0, 1.0)
			r8 = abs(r6)
			r6 = (r8 + (-0.0))
			r8 = (r2 + r5)
			r5 = fma(0, r6, r9)
			r9 = (1.0 / r3)
			r6 = (r1 * r9)
			r9 = (r4 * 2.0)
			r2 = floor(r9)
			r9 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r10 = (r2 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r2 < 0.0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = (r6 + 0)
			r12 = (r9 * 2.0)
			r13 = floor(r12)
			r12 = (r6 + (-0.82999998331069946))
			r14 = (r7 * 2.0)
			r15 = (r4 + r7)
			r16 = floor(r14)
			r14 = fma(0.69230774521122507, r10, 0.5899999737739563)
			r17 = fma(0.69230774521122507, r10, 0.5899999737739563)
			r10 = (0.0 - r2)
			r2 = (r10 + r11)
			r11 = (r6 + (-0.51999998092651367))
			r10 = fma((-2.94117618184604), r12, 0.5)
			r18 = fma(r15, 0.5, (-0.5))
			r15 = fma((-2.94117618184604), r12, 0.5)
			r12 = (r13 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r9 + r7)
			r20 = fma((-1.4516128536069557), r11, 0.94999998807907104)
			r21 = fma((-1.4516128536069557), r11, 0.94999998807907104)
			r11 = (r4 + r9)
			r22 = (r1 * (-0.014499555797527194))
			r23 = (r18 * 0.052359879016876221)
			r18 = (r16 < 0.0)
			r24 = (r18 and 1.0 or 0.0)
			r18 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r2 * 1)
			r2 = (r16 > 0.0)
			r16 = (r2 and 1.0 or 0.0)
			r2 = fma(r23, 2.0, 0.052359879016876221)
			r23 = (r13 > 0.0)
			r13 = (r23 and 1.0 or 0.0)
			r23 = (r6 >= 0.51999998092651367)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r12 * 0)
			r12 = (0.0 - r24)
			r24 = (r12 + r16)
			r16 = (r6 >= 0)
			r12 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r19)
			r19 = (r16 + r13)
			r13 = (r2 * r27)
			r16 = (r6 >= 0.82999998331069946)
			r29 = (r16 and 1.0 or 0.0)
			r16 = (r24 * 1)
			r24 = fma(r12, (-0.5899999737739563), 0.5899999737739563)
			r30 = fma(r12, (-0.5899999737739563), 0.5899999737739563)
			r31 = (0.0 - r28)
			r32 = fma(r12, r31, r12)
			r31 = (r19 * 1)
			r19 = (r18 * 0)
			r18 = exp2(r22)
			r22 = fma(r23, 2.0, 0)
			r23 = fma(r17, r32, r30)
			r17 = (0.0 - r29)
			r30 = fma(r28, r17, r28)
			r17 = (r6 >= 1)
			r6 = (r17 and 1.0 or 0.0)
			r17 = fma(r14, r32, r24)
			r24 = (r27 * r26)
			r27 = (r31 * r11)
			r14 = fma(r21, r30, r23)
			r23 = A.ScaleAttr[2]
			r21 = (0.0 - r6)
			r32 = fma(r29, r21, r29)
			r29 = fma(r20, r30, r17)
			r30 = fma(r24, (-2.0), r26)
			r24 = fma(r19, 2.0, 0)
			r19 = (r16 * r25)
			r26 = fma(r27, (-2.0), r11)
			r27 = fma(r15, r32, r14)
			r15 = fma(r10, r32, r29)
			r32 = (r22 * r31)
			r31 = (r24 * r16)
			r16 = (r7 + (-0.5))
			r7 = (r4 + (-0.5))
			r29 = fma(r19, (-2.0), r25)
			r25 = (r9 + (-0.5))
			r9 = fma(r18, (-100.00009536752259), 100.00009536752259)
			r18 = fma(r13, (-2.0), r2)
			r13 = fma(r32, (-2.0), r22)
			r32 = fma(r31, (-2.0), r24)
			r31 = fma(r16, 6.2831854820251465, r30)
			r30 = fma(r7, 0, r26)
			r7 = fma(r25, 0, r29)
			r25 = (r5 * D[3][2])
			r29 = fma(r6, 0, r15)
			r15 = fma(r6, 0, r27)
			r27 = (r5 * D[3][3])
			r5 = fma(r18, r9, r31)
			r18 = fma(r13, r9, r30)
			r13 = fma(r32, r9, r7)
			r9 = (r29 * r25)
			r29 = (r15 * r27)
			r27 = cos(r5)
			K[12] = (r8 * r9)
			r8 = sin(r5)
			r5 = sin(r18)
			K[26] = (r29 * r23)
			r23 = cos(r18)
			r18 = sin(r13)
			r29 = cos(r13)
			K[24] = (r27 * r23)
			r13 = (r5 * r18)
			r9 = (r23 * r29)
			K[23] = (r27 * r29)
			K[22] = (0.0 - r8)
			r15 = (r23 * r18)
			r18 = (r5 * r29)
			K[18] = (r27 * r5)
			K[17] = fma(r8, r9, r13)
			r13 = (0.0 - r15)
			K[7] = fma(r8, r18, r13)
			r18 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r15 = A.LocalDiffAttr[1]
			r9 = A.LocalDiffAttr[2]
			r27 = A.LocalDiffAttr[3]
			r5 = (r18 * D[4][1])
			r29 = (r18 * D[6][1])
			r23 = (r18 * D[5][1])
			r18 = fma(r8, D[4][2], r5)
			r5 = fma(r8, D[6][2], r29)
			r29 = fma(r8, D[5][2], r23)
			r8 = fma(r13, D[4][3], r18)
			r18 = (r15 * D[6][1])
			r23 = (r15 * D[5][1])
			r25 = (r15 * D[4][1])
			r15 = fma(r13, D[6][3], r5)
			K[11] = fma(r13, D[5][3], r29)
			r13 = fma(r9, D[6][2], r18)
			r18 = fma(r9, D[5][2], r23)
			r23 = fma(r9, D[4][2], r25)
			K[10] = (K[11] + D[5][4])
			K[9] = (r15 + D[6][4])
			r15 = fma(r27, D[6][3], r13)
			r13 = fma(r27, D[5][3], r18)
			r18 = fma(r27, D[4][3], r23)
			K[15] = (r8 + D[4][4])
			K[14] = (0.0 + r15)
			K[20] = (0.0 + r13)
			K[19] = (0.0 + r18)
			r18 = (r1 * 0.5)
			r13 = trunc(r18)
			r18 = toint(r13)
			r13 = u32(r18)
			r15 = (i2f(1038323255) * r13)
			r13 = trunc(r15)
			r15 = mx(r13, 0.0)
			r13 = touint(r15)
			r15 = imul(9, tobit(r13))
			r8 = tobit(0 - r15)
			r15 = tobit(r18 + r8)
			r8 = u32(r15)
			r15 = (i2f(1038323255) * r8)
			r8 = trunc(r15)
			r15 = mx(r8, 0.0)
			r8 = touint(r15)
			r15 = tobit(tobit(r13) + tobit(r8))
			r13 = imul(9, r15)
			r8 = tobit(0 - r13)
			r13 = tobit(r18 + r8)
			r8 = (u32(r13) >= u32(9))
			r13 = tobit(0 - r15)
			r15 = tobit(r13 + ((r8 and tobit(-1) or 0)))
			r8 = (1 * r4)
			r4 = (r18 >= 9)
			r13 = abs(((r4 and tobit(-1) or 0)))
			r4 = imul(9, r15)
			r15 = floor(r8)
			r27 = tobit(r18 + r4)
			r4 = tobit(0 - r13)
			r23 = tobit(r4 + 1)
			r4 = (true and r27 or tobit(-1))
			r27 = (0.0 - r15)
			r15 = (r8 + r27)
			r27 = imul(r23, r4)
			r4 = (1.0 / r3)
			r3 = (r15 * 9)
			r15 = trunc(r3)
			r3 = toint(r15)
			r15 = (r1 * 9)
			r1 = imul(r13, 8)
			r13 = tobit(r1 + r27)
			r27 = (r15 * r4)
			r15 = trunc(r27)
			r27 = toint(r15)
			r15 = imul(0, r13)
			r13 = rshift(u32(r3), 16)
			r4 = imul(0, tobit(r13))
			r13 = band(r4, 65535)
			r4 = lshift(r3, 16)
			r1 = bor(r13, r4)
			r13 = imul(0, r3)
			r4 = tobit(r13 + r18)
			r13 = imul(0, r27)
			r27 = tobit(r13 + r15)
			r15 = imul(0, r4)
			r4 = tobit(r15 + r27)
			r27 = imul(1, r3)
			r3 = tobit(r27 + r4)
			r27 = u32(r3)
			r4 = (i2f(1038323255) * r27)
			r27 = trunc(r4)
			r4 = mx(r27, 0.0)
			r27 = touint(r4)
			r4 = imul(9, tobit(r27))
			r15 = tobit(0 - r4)
			r4 = tobit(r3 + r15)
			r15 = u32(r4)
			r4 = (i2f(1038323255) * r15)
			r15 = trunc(r4)
			r4 = mx(r15, 0.0)
			r15 = touint(r4)
			r4 = tobit(tobit(r27) + tobit(r15))
			r27 = imul(9, r4)
			r15 = tobit(0 - r27)
			r27 = tobit(r3 + r15)
			r15 = (u32(r27) >= u32(9))
			r27 = tobit(0 - r4)
			r4 = tobit(r27 + ((r15 and tobit(-1) or 0)))
			r15 = imul(9, r4)
			r4 = tobit(r3 + r15)
			r3 = (true and r4 or tobit(-1))
			r4 = band(r3, 3)
			r3 = (0.0 - W[17][1])
			r15 = (K[15] + r3)
			r3 = (r15 * r15)
			r15 = (0.0 - W[17][2])
			r27 = (K[10] + r15)
			r15 = fma(r27, r27, r3)
			r27 = (0.0 - W[17][3])
			r3 = (K[9] + r27)
			r27 = fma(r3, r3, r15)
			r15 = sqrt(r27)
			r27 = i2f(r1)
			r1 = tobit(r4 + tobit(-3))
			K[13] = (r15 > 2)
			r4 = mn(r15, 2)
			K[25] = (r4 * 0.5)
			r4 = (r1 >= 0)
			r1 = (r4 and 0.0 or 1.40129846E-45)
			r4 = r1
			if K[13] then
				r4 = 15
			end
			r1 = r4
			if K[13] then
				r3 = (1.0 / r4)
				r1 = r3
			end
			if K[13] then
				r3 = mx(r15, 15)
				r27 = r3
			end
			K[27] = r27
			if K[13] then
				r3 = (r27 * r1)
				K[27] = r3
			end
			K[8] = (0.0 - K[15])
			K[21] = (0.0 - K[10])
			K[16] = (0.0 - K[9])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if (not r5) then
				r8 = (-0.5)
			end
			if (not r7) then
				r7 = (-0.5)
			else
				r7 = 0.5
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r7)
			r7 = (K[26] * r5)
			r5 = (K[12] * r8)
			r8 = (r7 * K[22])
			r6 = (r7 * K[24])
			r9 = fma(r5, K[23], r8)
			r8 = (r7 * K[18])
			r7 = fma(r5, K[17], r6)
			r6 = (0.0 + r9)
			r9 = fma(r5, K[7], r8)
			r5 = (0.0 + r7)
			r7 = (r6 * W[12][1])
			r8 = (r6 * W[13][1])
			r10 = (r6 * W[14][1])
			r6 = (0.0 + r9)
			r9 = fma(r5, W[12][2], r7)
			r7 = fma(r5, W[13][2], r8)
			r8 = fma(r5, W[14][2], r10)
			r5 = fma(r6, W[12][3], r9)
			r9 = fma(r6, W[13][3], r7)
			r7 = fma(r6, W[14][3], r8)
			r8 = (r5 + W[12][4])
			r5 = (r9 + W[13][4])
			r9 = (r7 + W[14][4])
			r7 = (r8 * r8)
			r6 = fma(r5, r5, r7)
			r7 = fma(r9, r9, r6)
			r6 = sqrt(r7)
			r10 = (K[10] + r5)
			r11 = (K[9] + r9)
			r12 = (r6 > 0.0)
			r6 = (K[15] + r8)
			r13 = K[11]
			r14 = r6
			r15 = r10
			r16 = r11
			if r12 then
				r12 = (K[19] * K[19])
				r17 = rsq(r7)
				r7 = (K[14] + 9.99999997E-07)
				r18 = (0.0 < D[2][4])
				r19 = fma(K[20], K[20], r12)
				r20 = fma(r7, r7, r19)
				r19 = (r8 * r17)
				r8 = sqrt(r20)
				r21 = (r5 * r17)
				r5 = (r9 * r17)
				r9 = r12
				r12 = r8
				if r18 then
					r9 = K[20]
				end
				r17 = r9
				if r18 then
					r13 = r7
				end
				r9 = (r8 > 0.0)
				r8 = r13
				if r18 then
					r12 = K[19]
				end
				r13 = r12
				if (not r18) then
					r18 = (K[19] * K[19])
					r12 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[20], K[20], r18)
					r18 = fma(r7, r7, r24)
					r24 = rsq(r18)
					r18 = (r12 * r12)
					r12 = fma(r22, r22, r18)
					r18 = (K[20] * r24)
					r22 = fma(r23, r23, r12)
					r23 = (K[19] * r24)
					r12 = sqrt(r22)
					r22 = (r7 * r24)
					r24 = (r18 * r12)
					r18 = (r23 * r12)
					r23 = (r22 * r12)
					r13 = r18
					r17 = r24
					r8 = r23
				end
				if r9 then
					r9 = (r13 * 0.10000000149011612)
					r13 = rsq(r20)
					r20 = (r17 * 0.10000000149011612)
					r17 = (K[19] * r13)
					r23 = (K[20] * r13)
					r24 = (r7 * r13)
					r7 = (r8 * 0.10000000149011612)
					r8 = (r17 * r19)
					r19 = fma(r23, r21, r8)
					r21 = fma(r24, r5, r19)
					r5 = fma(r21, r9, r6)
					r9 = fma(r21, r20, r10)
					r10 = fma(r21, r7, r11)
					r14 = r5
					r15 = r9
					r16 = r10
				end
			end
			r10 = (K[8] + r14)
			r14 = fma(K[25], r10, K[15])
			r9 = r14
			if K[13] then
				r14 = fma(r10, K[27], K[15])
				r9 = r14
			end
			r14 = (K[21] + r15)
			r15 = fma(K[25], r14, K[10])
			r10 = (K[16] + r16)
			r16 = r15
			if K[13] then
				r15 = fma(r14, K[27], K[10])
				r16 = r15
			end
			r15 = fma(K[25], r10, K[9])
			r14 = r15
			if K[13] then
				r15 = fma(r10, K[27], K[9])
				r14 = r15
			end
			r15 = (r9 * W[9][1])
			r10 = (r9 * W[11][1])
			r5 = (r9 * W[10][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r16, W[9][2], r15)
			r15 = fma(r16, W[11][2], r10)
			r10 = fma(r16, W[10][2], r5)
			r5 = fma(r16, W[8][2], r11)
			r16 = fma(r14, W[11][3], r15)
			r15 = fma(r14, W[9][3], r9)
			r9 = fma(r14, W[10][3], r10)
			r10 = fma(r14, W[8][3], r5)
			r5 = (r16 + W[11][4])
			r16 = (r9 + W[10][4])
			r9 = (r15 + W[9][4])
			r15 = (r10 + W[8][4])
			r2 = r15
			r4 = r9
			r1 = r16
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

