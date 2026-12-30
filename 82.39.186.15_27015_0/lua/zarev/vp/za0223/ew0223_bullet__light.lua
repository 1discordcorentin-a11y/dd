-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__light.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r8 = A.ScaleAttr[4]
			r9 = floor(r7)
			r7 = (r3 + 0)
			r10 = (r1 + D[2][4])
			r11 = (r5 * 2.0)
			r12 = floor(r11)
			r11 = (r9 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.36000001430511475))
			r14 = (r9 < 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (r5 + r2)
			r15 = (0.0 - r9)
			r9 = (r13 + r15)
			r13 = fma(r7, (-2.8235294942624836), 1)
			r15 = (r2 * 2.0)
			r16 = floor(r15)
			r15 = fma(r7, (-2.8235294942624836), 1)
			r7 = (r3 + (-0.17000000178813934))
			r17 = (r12 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r12 < 0.0)
			r12 = (r17 and 1.0 or 0.0)
			r17 = (r4 + r5)
			r19 = fma((-1.7368419030036426), r7, 0.51999998092651367)
			r20 = fma(r11, (-0.29687500291038316), 0.18999999761581421)
			r21 = fma((-1.7368419030036426), r7, 0.51999998092651367)
			r7 = fma(r11, (-0.29687500291038316), 0.18999999761581421)
			r11 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = (0.0 - r12)
			r12 = (r18 + r24)
			r18 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r26 = (r4 + r2)
			r27 = fma(r17, 0.5, (-0.5))
			r17 = fma(r14, 0.5, (-0.5))
			r14 = (r16 > 0.0)
			r28 = (r14 and 1.0 or 0.0)
			r14 = (r16 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r10 * r10)
			r29 = fma(r26, 0.5, (-0.5))
			r26 = (r27 * 0)
			r27 = (r17 * 0)
			r17 = (0.0 - r16)
			r16 = (r28 + r17)
			r17 = (r14 * 0)
			r14 = (r29 * 0)
			r29 = fma(r26, 2.0, 0)
			r26 = fma(r27, 2.0, 0)
			r27 = (r17 * 0.5)
			r28 = (r27 * 0)
			r27 = (r17 * 0.5)
			r30 = (r27 * (-1))
			r27 = fma(r14, 2.0, 0)
			r14 = (r3 >= 0)
			r31 = (r14 and 1.0 or 0.0)
			r14 = (r17 * 0.5)
			r17 = (r14 * 0)
			r14 = fma(r10, r18, r28)
			r18 = (r3 >= 0.17000000178813934)
			r28 = (r18 and 1.0 or 0.0)
			r18 = fma(r10, r24, r30)
			r30 = fma(r10, r25, r17)
			r25 = fma(r14, r8, r11)
			r14 = (0.0 - r28)
			r11 = fma(r31, r14, r31)
			r14 = fma(r31, (-1), 1)
			r10 = fma(r31, (-1), 1)
			r31 = fma(r18, r8, r22)
			r22 = fma(r30, r8, r23)
			r23 = (r25 * D[4][1])
			r30 = (r25 * D[5][1])
			r8 = fma(r13, r11, r14)
			r14 = (r3 >= 0.36000001430511475)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r25 * D[6][1])
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r31, D[4][2], r23)
			r23 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r24 = fma(r31, D[5][2], r30)
			r30 = (r16 * 0)
			r16 = fma(r15, r11, r10)
			r11 = (r12 * 0)
			r12 = fma(r22, D[4][3], r25)
			r25 = (0.0 - r13)
			r10 = fma(r28, r25, r28)
			r28 = fma(r31, D[6][2], r14)
			r14 = fma(r22, D[5][3], r24)
			r24 = (0.0 - r3)
			r31 = fma(r13, r24, r13)
			K[23] = (r12 + D[4][4])
			r12 = fma(r19, r10, r8)
			r8 = fma(r22, D[6][3], r28)
			K[13] = (r14 + D[5][4])
			r14 = (r9 * 0)
			r9 = fma(r21, r10, r16)
			r10 = (0.0 - K[23])
			r16 = (r10 + W[17][1])
			r10 = fma(r20, r31, r12)
			K[7] = (r8 + D[6][4])
			r8 = (0.0 - K[13])
			r20 = (r8 + W[17][2])
			r8 = fma(r7, r31, r9)
			r9 = (r16 * r16)
			r7 = (r11 * r23)
			r31 = (0.0 - K[7])
			r12 = (r31 + W[17][3])
			r31 = (r30 * r18)
			r21 = (r14 * r17)
			r28 = fma(r20, r20, r9)
			r9 = fma(r7, (-2.0), r23)
			r7 = fma(r31, (-2.0), r18)
			r18 = A.ScaleAttr[2]
			r31 = fma(r21, (-2.0), r17)
			r17 = (r2 + (-0.5))
			r2 = (r27 * r14)
			r14 = fma(r12, r12, r28)
			r28 = (r4 + (-0.5))
			r4 = rsq(r14)
			r21 = sqrt(r14)
			r14 = (r29 * r11)
			r11 = (r26 * r30)
			r30 = (r5 + (-0.5))
			r5 = fma(r2, (-2.0), r27)
			r2 = fma(r17, 6.2831854820251465, r31)
			r31 = fma(r28, 0, r9)
			r28 = fma(r14, (-2.0), r29)
			r29 = fma(r11, (-2.0), r26)
			r26 = fma(r30, 0, r7)
			r30 = fma(r3, 0, r10)
			K[25] = (r12 * r4)
			r12 = fma(r3, 0, r8)
			r8 = fma(r5, r1, r2)
			K[10] = (r16 * r4)
			K[11] = (r20 * r4)
			r4 = fma(r28, r1, r31)
			r28 = (0.0 - W[1][2])
			r31 = (K[25] * r28)
			r28 = fma(r29, r1, r26)
			r29 = (r6 * r30)
			r30 = (r12 * r18)
			r18 = (0.0 - W[1][3])
			r12 = (K[10] * r18)
			r18 = (0.0 - W[1][3])
			r6 = (0.0 - r31)
			r31 = fma(K[11], r18, r6)
			K[22] = (r29 * D[3][2])
			r29 = (0.0 - W[1][1])
			r18 = (K[11] * r29)
			r29 = (0.0 - W[1][1])
			r6 = (0.0 - r12)
			r12 = fma(K[25], r29, r6)
			r6 = (r31 * r31)
			r29 = cos(r4)
			r26 = sin(r4)
			r4 = (0.0 - W[1][2])
			r1 = (0.0 - r18)
			r18 = fma(K[10], r4, r1)
			r4 = sin(r28)
			r1 = cos(r28)
			K[24] = (r30 * D[3][3])
			r30 = cos(r8)
			r28 = fma(r12, r12, r6)
			r6 = sin(r8)
			r8 = mn(r21, 3)
			r21 = fma(r18, r18, r28)
			r28 = rsq(r21)
			r21 = (r29 * r4)
			r20 = (r26 * r4)
			r4 = (r26 * r1)
			r16 = (r29 * r1)
			K[15] = (r30 * r29)
			K[14] = (r30 * r26)
			K[17] = (r30 * r1)
			K[16] = (0.0 - r6)
			r1 = (0.0 - r21)
			K[26] = fma(r6, r4, r1)
			K[21] = fma(r6, r16, r20)
			K[18] = (r18 * r28)
			K[27] = (r12 * r28)
			K[8] = (r31 * r28)
			r31 = (K[10] * K[18])
			r28 = (K[25] * K[27])
			r12 = (0.0 - r31)
			K[12] = fma(K[25], K[8], r12)
			r12 = (0.0 - r28)
			K[9] = fma(K[11], K[18], r12)
			r12 = (K[11] * K[8])
			r28 = (0.0 - r12)
			K[19] = fma(K[10], K[27], r28)
			K[20] = (r8 * 0.33333333333333331)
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[22] * r5)
			r5 = (K[24] * r8)
			r8 = (r5 * K[16])
			r7 = (r5 * K[15])
			r6 = (r5 * K[14])
			r5 = fma(r9, K[17], r8)
			r8 = fma(r9, K[21], r7)
			r7 = fma(r9, K[26], r6)
			r9 = (0.0 + r5)
			r5 = (0.0 + r8)
			r8 = (K[8] * r9)
			r6 = (K[18] * r9)
			r10 = (K[27] * r9)
			r9 = (0.0 + r7)
			r7 = fma(K[9], r5, r8)
			r8 = fma(K[12], r5, r10)
			r10 = fma(K[10], r9, r7)
			r7 = fma(K[19], r5, r6)
			r6 = fma(K[11], r9, r8)
			r8 = (0.0 + r10)
			r10 = fma(K[25], r9, r7)
			r7 = (0.0 + r6)
			r6 = fma(K[20], r8, K[23])
			r8 = (0.0 + r10)
			r10 = fma(K[20], r7, K[13])
			r7 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r5 = fma(r8, K[20], K[7])
			r8 = (r6 * W[10][1])
			r11 = (r6 * W[11][1])
			r6 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[8][2], r9)
			r9 = fma(r10, W[11][2], r11)
			r11 = fma(r5, W[9][3], r6)
			r6 = fma(r10, W[10][2], r8)
			r8 = fma(r5, W[8][3], r7)
			r7 = (r11 + W[9][4])
			r11 = fma(r5, W[10][3], r6)
			r6 = (r8 + W[8][4])
			r8 = fma(r5, W[11][3], r9)
			r5 = (r11 + W[10][4])
			r11 = (r8 + W[11][4])
			r2 = r6
			r3 = r7
			r1 = r5
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

