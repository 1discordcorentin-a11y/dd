-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__snow00.lua
local H = ...
local abs = H.abs
local arshift = H.arshift
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			K[29] = mn(0.0, r4)
			r2 = fma(r6, (-0.5), 1.0)
			r6 = fma(r7, (-0.5), 0.5)
			r7 = abs(r8)
			r8 = (r7 + (-0.0))
			r7 = (r2 * 1)
			r2 = (0.0 - r6)
			K[23] = (r2 + 1.0)
			r2 = fma(0, r8, r7)
			r7 = (K[29] + (-0.0))
			r8 = clamp(r7, 0.0, 1.0)
			r7 = abs(K[23])
			r6 = (r7 + (-0.0))
			r7 = (r8 + r5)
			r8 = fma(0, r6, r2)
			r2 = (1.0 / r3)
			r6 = (r1 * r2)
			r2 = (r4 * 2.0)
			r5 = floor(r2)
			r2 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r10 = (r5 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r6 >= 0.51999998092651367)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r5 < 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r6 + 0)
			r13 = (r2 * 2.0)
			r14 = floor(r13)
			r13 = (r9 * 2.0)
			r15 = (r4 + r9)
			r16 = floor(r13)
			r13 = fma(0.69230774521122507, r10, 0.5899999737739563)
			r17 = fma(0.69230774521122507, r10, 0.5899999737739563)
			r10 = (0.0 - r5)
			r5 = (r10 + r11)
			r11 = (r6 + (-0.51999998092651367))
			r10 = (r2 + r9)
			r18 = fma(r15, 0.5, (-0.5))
			r15 = (r14 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = fma((-0.77499993667007061), r11, 0.94999998807907104)
			r20 = fma((-0.77499993667007061), r11, 0.94999998807907104)
			r11 = (r4 + r2)
			r21 = (r14 > 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = (r6 + (-0.92000001668930054))
			r22 = (r16 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r1 * (-0.014499555797527194))
			r24 = (r16 > 0.0)
			r16 = (r24 and 1.0 or 0.0)
			r24 = fma(r11, 0.5, (-0.5))
			r11 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (0.0 - r19)
			r19 = (r27 + r14)
			r14 = fma((-8.0000014901164302), r21, 0.63999998569488525)
			r27 = (r6 >= 0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r10, 0.5, (-0.5))
			r10 = (0.0 - r23)
			r23 = (r10 + r16)
			r10 = (r18 * 0.052359879016876221)
			r18 = (r5 * 1)
			r5 = fma((-8.0000014901164302), r21, 0.63999998569488525)
			r21 = exp2(r22)
			r22 = fma(r28, (-0.5899999737739563), 0.5899999737739563)
			r16 = fma(r28, (-0.5899999737739563), 0.5899999737739563)
			r29 = (0.0 - r12)
			r30 = fma(r28, r29, r28)
			r28 = (r6 >= 0.92000001668930054)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r10, 2.0, 0.052359879016876221)
			r10 = (r6 >= 1)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r19 * 1)
			r19 = (r24 * 0)
			r24 = fma(r17, r30, r16)
			r16 = (0.0 - r29)
			r17 = fma(r12, r16, r12)
			r12 = fma(r13, r30, r22)
			r13 = (r28 * r18)
			r30 = (r18 * r26)
			r18 = (r27 * 0)
			r27 = (r23 * 1)
			r23 = fma(r20, r17, r24)
			r20 = (0.0 - r6)
			r24 = fma(r29, r20, r29)
			r20 = fma(r15, r17, r12)
			r12 = (r10 * r11)
			r17 = fma(r30, (-2.0), r26)
			r26 = fma(r19, 2.0, 0)
			r19 = fma(r18, 2.0, 0)
			r18 = (r27 * r25)
			r30 = fma(r14, r24, r23)
			r14 = A.ScaleAttr[2]
			r23 = fma(r5, r24, r20)
			r24 = fma(r12, (-2.0), r11)
			r11 = (r26 * r10)
			r10 = (r19 * r27)
			r27 = (r9 + (-0.5))
			r9 = (r4 + (-0.5))
			r12 = fma(r18, (-2.0), r25)
			r18 = (r2 + (-0.5))
			r2 = fma(r21, (-100.00009536752259), 100.00009536752259)
			r21 = fma(r13, (-2.0), r28)
			r13 = fma(r11, (-2.0), r26)
			r11 = fma(r10, (-2.0), r19)
			r10 = fma(r27, 6.2831854820251465, r17)
			r17 = fma(r9, 0, r24)
			r24 = fma(r18, 0, r12)
			r18 = fma(r6, 0, r23)
			r23 = fma(r6, 0, r30)
			r6 = (r8 * D[3][3])
			r30 = (r8 * D[3][2])
			r8 = fma(r21, r2, r10)
			r21 = fma(r13, r2, r17)
			r13 = fma(r11, r2, r24)
			r2 = (r23 * r6)
			r6 = (r18 * r30)
			r30 = cos(r8)
			K[9] = (r2 * r14)
			r2 = sin(r8)
			r8 = sin(r21)
			K[8] = (r7 * r6)
			r7 = cos(r21)
			r21 = sin(r13)
			r6 = cos(r13)
			K[14] = (r30 * r7)
			r13 = (r8 * r21)
			r14 = (r7 * r6)
			K[31] = (r30 * r6)
			K[26] = (0.0 - r2)
			r18 = (r7 * r21)
			r21 = (r8 * r6)
			K[22] = (r30 * r8)
			K[21] = fma(r2, r14, r13)
			r13 = (0.0 - r18)
			K[7] = fma(r2, r21, r13)
			r21 = A.LocalPosAttr[1]
			K[28] = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r13 = A.LocalDiffAttr[1]
			r18 = A.LocalDiffAttr[2]
			r14 = A.LocalDiffAttr[3]
			r30 = (r21 * D[6][1])
			r8 = (r21 * D[4][1])
			r6 = (r21 * D[5][1])
			r21 = fma(K[28], D[4][2], r8)
			r8 = fma(K[28], D[5][2], r6)
			r6 = (r13 * D[6][1])
			r7 = (r13 * D[5][1])
			r23 = (r13 * D[4][1])
			K[30] = fma(r2, D[4][3], r21)
			K[27] = fma(r2, D[5][3], r8)
			r8 = fma(K[28], D[6][2], r30)
			r30 = fma(r18, D[6][2], r6)
			r6 = fma(r18, D[5][2], r7)
			r7 = fma(r18, D[4][2], r23)
			r23 = fma(r2, D[6][3], r8)
			r2 = fma(r14, D[6][3], r30)
			r30 = fma(r14, D[5][3], r6)
			r6 = fma(r14, D[4][3], r7)
			K[15] = (K[30] + D[4][4])
			K[18] = (r23 + D[6][4])
			K[12] = (K[27] + D[5][4])
			K[11] = (0.0 + r2)
			K[25] = (0.0 + r30)
			K[13] = (0.0 + r6)
			r6 = (1.0 / r3)
			r3 = (r1 * 0.5)
			r30 = trunc(r3)
			r3 = toint(r30)
			r30 = u32(r3)
			r2 = (i2f(1038323255) * r30)
			r30 = trunc(r2)
			r2 = mx(r30, 0.0)
			r30 = touint(r2)
			r2 = imul(9, tobit(r30))
			r23 = tobit(0 - r2)
			r2 = tobit(r3 + r23)
			r23 = u32(r2)
			r2 = (i2f(1038323255) * r23)
			r23 = trunc(r2)
			r2 = mx(r23, 0.0)
			r23 = touint(r2)
			r2 = (r1 * 9)
			r1 = tobit(tobit(r30) + tobit(r23))
			r30 = (r2 * r6)
			r2 = imul(9, r1)
			r6 = tobit(0 - r2)
			r2 = tobit(r3 + r6)
			r6 = (u32(r2) >= u32(9))
			r2 = tobit(0 - r1)
			r1 = tobit(r2 + ((r6 and tobit(-1) or 0)))
			r6 = (1 * r4)
			r4 = floor(r6)
			r2 = (r3 >= 9)
			r23 = imul(9, r1)
			r1 = abs(((r2 and tobit(-1) or 0)))
			r2 = tobit(r3 + r23)
			r23 = (0.0 - r4)
			r4 = (r6 + r23)
			r23 = (true and r2 or tobit(-1))
			r2 = tobit(0 - r1)
			r6 = tobit(r2 + 1)
			r2 = (9 * r4)
			r4 = trunc(r2)
			r2 = toint(r4)
			r4 = imul(r6, r23)
			r6 = trunc(r30)
			r30 = toint(r6)
			r6 = imul(r1, 8)
			r1 = tobit(r6 + r4)
			r6 = imul(0, r2)
			r4 = tobit(r6 + r3)
			r3 = imul(0, r1)
			r1 = imul(0, r30)
			r30 = tobit(r1 + r3)
			r3 = imul(0, r4)
			r4 = tobit(r3 + r30)
			r3 = imul(1, r2)
			r2 = tobit(r3 + r4)
			r3 = u32(r2)
			r4 = (i2f(1038323255) * r3)
			r3 = trunc(r4)
			r4 = mx(r3, 0.0)
			r3 = touint(r4)
			r4 = imul(9, tobit(r3))
			r30 = tobit(0 - r4)
			r4 = tobit(r2 + r30)
			r30 = u32(r4)
			r4 = (i2f(1038323255) * r30)
			r30 = trunc(r4)
			r4 = mx(r30, 0.0)
			r30 = touint(r4)
			r4 = tobit(tobit(r3) + tobit(r30))
			r30 = imul(9, r4)
			r3 = tobit(0 - r30)
			r30 = tobit(r2 + r3)
			r3 = (u32(r30) >= u32(9))
			r30 = tobit(0 - r4)
			r4 = tobit(r30 + ((r3 and tobit(-1) or 0)))
			r3 = imul(9, r4)
			r4 = tobit(r2 + r3)
			r3 = (true and r4 or tobit(-1))
			r4 = band(r3, 3)
			r2 = arshift(r3, 31)
			r30 = (r4 >= 0)
			r1 = (r30 and 0 or 1)
			r30 = band(r2, 3)
			r2 = (r4 > 0)
			r6 = tobit(r3 + r30)
			r30 = tobit(0 - ((r2 and tobit(-1) or 0)))
			r2 = tobit(0 - r1)
			r1 = tobit(r30 + r2)
			r30 = tobit(r4 + tobit(-1))
			r2 = tobit(r4 + tobit(-2))
			r4 = (r30 >= 0)
			r3 = (r4 and 0 or 1)
			r4 = (r2 >= 0)
			r23 = (r4 and 0 or 1)
			r4 = (0.0 - W[17][2])
			r14 = (K[12] + r4)
			r4 = (r30 > 0)
			r30 = (r2 > 0)
			r2 = (0.0 - W[17][1])
			r7 = (K[15] + r2)
			r2 = tobit(0 - ((r4 and tobit(-1) or 0)))
			r4 = tobit(0 - r3)
			r3 = tobit(r2 + r4)
			r4 = tobit(0 - ((r30 and tobit(-1) or 0)))
			r30 = tobit(0 - r23)
			r23 = tobit(r4 + r30)
			r4 = abs(r3)
			r3 = (r7 * r7)
			r7 = fma(r14, r14, r3)
			r14 = arshift(r6, 2)
			r6 = lshift(r14, 4)
			r14 = tobit(r6 + 576)
			r6 = rshift(u32(r14), 2)
			r14 = rshift(r6, 2)
			r3 = band(tobit(r6), 3)
			r30 = S[tobit(r14)][r3 + 1]
			r14 = tobit(tobit(r6) + 1)
			r6 = rshift(u32(r14), 2)
			r3 = band(r14, 3)
			r14 = S[tobit(r6)][r3 + 1]
			r3 = (0.0 - W[17][3])
			r6 = (K[18] + r3)
			r3 = fma(r6, r6, r7)
			r7 = sqrt(r3)
			r3 = r7
			r6 = i2f(r23)
			r23 = mn(r7, 2)
			K[16] = (r7 > 2)
			r2 = tobit(0 - r4)
			r4 = tobit(r2 + 1)
			K[17] = (r23 * 0.5)
			r23 = abs(r1)
			r1 = imul(f2i(r14), r4)
			r14 = tobit(0 - r23)
			r23 = tobit(r14 + 1)
			if K[16] then
				r14 = mx(r7, 10)
				r3 = r14
			end
			r14 = band(f2i(r30), 65535)
			r30 = band(r23, 65535)
			r23 = imul(r14, r30)
			r30 = tobit(r23 + r1)
			r1 = i2f(r30)
			K[10] = r3
			if K[16] then
				r1 = 10
			end
			if K[16] then
				r30 = (1.0 / r1)
				r6 = r30
			end
			if K[16] then
				r30 = (r3 * r6)
				K[10] = r30
			end
			K[20] = (0.0 - K[15])
			K[24] = (0.0 - K[12])
			K[19] = (0.0 - K[18])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r6 = K[29]
			r8 = K[23]
			if r7 then
				r6 = 0.5
			end
			r9 = r6
			if r5 then
				r8 = 0.5
			end
			r6 = r8
			if (not r7) then
				r9 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r9)
			r9 = (K[9] * r5)
			r5 = (K[8] * r6)
			r6 = (r9 * K[26])
			r7 = (r9 * K[14])
			r8 = fma(r5, K[31], r6)
			r6 = (r9 * K[22])
			r9 = fma(r5, K[21], r7)
			r7 = (0.0 + r8)
			r8 = fma(r5, K[7], r6)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r6 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = (0.0 + r8)
			r8 = fma(r5, W[12][2], r9)
			r9 = fma(r5, W[13][2], r6)
			r6 = fma(r5, W[14][2], r10)
			r5 = fma(r7, W[12][3], r8)
			r8 = fma(r7, W[13][3], r9)
			r9 = fma(r7, W[14][3], r6)
			r6 = (r5 + W[12][4])
			r5 = (r8 + W[13][4])
			r8 = (r9 + W[14][4])
			r9 = (r6 * r6)
			r7 = fma(r5, r5, r9)
			r9 = fma(r8, r8, r7)
			r7 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = (K[15] + r6)
			r11 = (K[18] + r8)
			r12 = (K[12] + r5)
			r13 = K[27]
			r14 = K[28]
			r15 = K[30]
			r16 = r7
			r17 = r12
			r18 = r11
			if r10 then
				r10 = (K[13] * K[13])
				r19 = rsq(r9)
				r9 = (K[11] + 9.99999997E-07)
				r20 = (0.0 < D[2][4])
				r21 = fma(K[25], K[25], r10)
				r10 = fma(r9, r9, r21)
				r21 = (r6 * r19)
				r6 = sqrt(r10)
				r22 = (r5 * r19)
				r5 = (r8 * r19)
				if r20 then
					r13 = K[13]
				end
				r8 = r13
				if r20 then
					r14 = K[25]
				end
				r13 = r14
				if r20 then
					r15 = r9
				end
				r14 = (r6 > 0.0)
				r6 = r15
				if (not r20) then
					r20 = (K[13] * K[13])
					r15 = A.LocalVecAttr[1]
					r19 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[25], K[25], r20)
					r20 = fma(r9, r9, r24)
					r24 = rsq(r20)
					r20 = (r15 * r15)
					r15 = (K[25] * r24)
					r25 = (K[13] * r24)
					r26 = (r9 * r24)
					r24 = fma(r19, r19, r20)
					r19 = fma(r23, r23, r24)
					r24 = sqrt(r19)
					r19 = (r15 * r24)
					r15 = (r25 * r24)
					r25 = (r26 * r24)
					r8 = r15
					r13 = r19
					r6 = r25
				end
				if r14 then
					r14 = rsq(r10)
					r10 = (K[13] * r14)
					r25 = (K[25] * r14)
					r19 = (r10 * r21)
					r21 = (r9 * r14)
					r14 = (r8 * 0.10000000149011612)
					r8 = fma(r25, r22, r19)
					r22 = fma(r21, r5, r8)
					r8 = (r13 * 0.10000000149011612)
					r13 = (r6 * 0.10000000149011612)
					r6 = fma(r22, r14, r7)
					r7 = fma(r22, r8, r12)
					r12 = fma(r22, r13, r11)
					r16 = r6
					r17 = r7
					r18 = r12
				end
			end
			r12 = (K[20] + r16)
			r16 = (K[24] + r17)
			r17 = (K[19] + r18)
			r18 = fma(K[17], r12, K[15])
			r7 = f2i(r18)
			if K[16] then
				r18 = fma(r12, K[10], K[15])
				r7 = f2i(r18)
			end
			r18 = fma(K[17], r16, K[12])
			r12 = fma(K[17], r17, K[18])
			r6 = f2i(r18)
			r18 = f2i(r12)
			if K[16] then
				r12 = fma(r16, K[10], K[12])
				r6 = f2i(r12)
			end
			if K[16] then
				r12 = fma(r17, K[10], K[18])
				r18 = f2i(r12)
			end
			r12 = (i2f(r7) * W[10][1])
			r17 = (i2f(r7) * W[11][1])
			r16 = (i2f(r7) * W[9][1])
			r22 = (i2f(r7) * W[8][1])
			r7 = fma(i2f(r6), W[10][2], r12)
			r12 = fma(i2f(r6), W[11][2], r17)
			r17 = fma(i2f(r6), W[9][2], r16)
			r16 = fma(i2f(r6), W[8][2], r22)
			r6 = fma(i2f(r18), W[11][3], r12)
			r12 = fma(i2f(r18), W[10][3], r7)
			r7 = fma(i2f(r18), W[9][3], r17)
			r17 = fma(i2f(r18), W[8][3], r16)
			r16 = (r6 + W[11][4])
			r6 = (r12 + W[10][4])
			r12 = (r7 + W[9][4])
			r7 = (r17 + W[8][4])
			r2 = r7
			r4 = r12
			r1 = r6
			r3 = r16
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

