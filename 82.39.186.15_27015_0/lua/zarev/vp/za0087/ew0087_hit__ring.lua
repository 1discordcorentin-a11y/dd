-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__ring.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[8] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r11) then
				r5 = 0
			end
			K[22] = r5
			if r13 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r9 * D[8][1])
				K[22] = r10
			end
			if r11 then
				r10 = (r9 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[12] = r10
			if r11 then
				r11 = (r9 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[26] = r2
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r13) then
				r5 = 0
			end
			K[14] = r5
			if r13 then
				r12 = (r5 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[27] = r2
			if r13 then
				r2 = (r5 * D[9][3])
				K[25] = r2
			else
				K[25] = 0
			end
			if r13 then
				r2 = (r5 * D[10][3])
				K[14] = r2
			end
			if (not r13) then
				K[27] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r12 = floor(r5)
			r5 = (r12 < 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (r12 > 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r13 * 2.0)
			r8 = floor(r5)
			r5 = (r2 * 2.0)
			r9 = floor(r5)
			r5 = (r3 + (-0.34000000357627869))
			r10 = (0.0 - r11)
			r11 = (r10 + r12)
			r12 = (r8 < 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r6 = (r3 + (-0.070000000298023224))
			r7 = (r3 + (-0.17000000178813934))
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(1.1785711510753156, r5, 2.8900001049041748)
			r16 = fma(1.1785711510753156, r5, 2.8900001049041748)
			r17 = fma(1.1785711510753156, r5, 2.8900001049041748)
			r5 = fma(r12, 12.28571443776695, 1)
			r18 = (r9 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r12, 12.28571443776695, 1)
			r20 = fma(r12, 12.28571443776695, 1)
			r12 = fma(5.9000002458691556, r6, 1.8600000143051147)
			r21 = fma(5.9000002458691556, r6, 1.8600000143051147)
			r22 = fma(5.9000002458691556, r6, 1.8600000143051147)
			r6 = fma(2.5882356034843124, r7, 2.4500000476837158)
			r23 = fma(2.5882356034843124, r7, 2.4500000476837158)
			r24 = fma(2.5882356034843124, r7, 2.4500000476837158)
			r7 = (0.0 - r10)
			r10 = (r7 + r8)
			r8 = (r9 > 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.62000000476837158))
			r7 = (r4 + r13)
			r25 = (r13 + r2)
			r26 = (r4 + r2)
			r27 = (0.0 - r19)
			r19 = (r27 + r9)
			r9 = fma(0.89473662746249538, r8, 3.2200000286102295)
			r27 = fma(0.89473662746249538, r8, 3.2200000286102295)
			r28 = fma(0.89473662746249538, r8, 3.2200000286102295)
			r8 = fma(r7, 0.5, (-0.5))
			r7 = fma(r25, 0.5, (-0.5))
			r25 = (r3 >= 0)
			r29 = (r25 and 1.0 or 0.0)
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (r3 >= 0.070000000298023224)
			r30 = (r26 and 1.0 or 0.0)
			r26 = (r8 * 0)
			r8 = (r7 * 0)
			r7 = fma(r29, (-1), 1)
			r31 = fma(r29, (-1), 1)
			r32 = fma(r29, (-1), 1)
			r33 = (r25 * 0)
			r25 = (0.0 - r30)
			r34 = fma(r29, r25, r29)
			r25 = fma(r26, 2.0, 0)
			r26 = fma(r8, 2.0, 0)
			r8 = fma(r33, 2.0, 0)
			r33 = (r3 >= 0.17000000178813934)
			r29 = (r33 and 1.0 or 0.0)
			r33 = fma(r5, r34, r7)
			r7 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = fma(r18, r34, r31)
			r18 = fma(r20, r34, r32)
			r34 = (r10 * 0)
			r10 = (r11 * 0)
			r11 = (0.0 - r29)
			r32 = fma(r30, r11, r30)
			r30 = (r19 * 0)
			r19 = (r3 >= 0.34000000357627869)
			r11 = (r19 and 1.0 or 0.0)
			r19 = (r2 + (-0.5))
			r2 = (r8 * r10)
			r20 = fma(r21, r32, r36)
			r21 = (0.0 - r11)
			r36 = fma(r29, r21, r29)
			r29 = fma(r22, r32, r18)
			r22 = (r25 * r34)
			r18 = fma(r12, r32, r33)
			r33 = fma(r2, (-2.0), r8)
			r8 = fma(r23, r36, r20)
			r23 = (r3 >= 0.62000000476837158)
			r20 = (r23 and 1.0 or 0.0)
			r23 = fma(r24, r36, r29)
			r29 = fma(r22, (-2.0), r25)
			r25 = fma(r6, r36, r18)
			r6 = (r10 * r35)
			r10 = (r34 * r7)
			r34 = (0.0 - r20)
			r18 = fma(r11, r34, r11)
			r34 = (r26 * r30)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = (r30 * r5)
			r30 = fma(r6, (-2.0), r35)
			r6 = fma(r10, (-2.0), r7)
			r10 = fma(r15, r18, r25)
			r15 = A.ScaleAttr[2]
			r25 = fma(r16, r18, r8)
			r8 = A.ScaleAttr[3]
			r16 = (0.0 - r3)
			r7 = fma(r20, r16, r20)
			r16 = fma(r11, (-2.0), r5)
			r11 = fma(r34, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = fma(r17, r18, r23)
			r18 = (r13 + (-0.5))
			r13 = fma(r27, r7, r25)
			r27 = fma(r19, 0, r30)
			r30 = fma(r9, r7, r10)
			r10 = A.ScaleAttr[4]
			r9 = fma(r26, 0, r6)
			r26 = fma(r28, r7, r4)
			r4 = fma(r18, 0, r16)
			r16 = fma(r3, 3.559999942779541, r13)
			r13 = (r1 + D[2][4])
			r18 = fma(r33, r1, r27)
			r27 = fma(r29, r1, r9)
			r9 = fma(r3, 3.559999942779541, r30)
			r30 = fma(r11, r1, r4)
			r4 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r29 = fma(r3, 3.559999942779541, r26)
			r26 = (r16 * r15)
			r15 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r33 = (r13 * r13)
			r7 = sin(r18)
			K[21] = (r26 * D[3][3])
			r26 = cos(r27)
			r28 = sin(r27)
			r27 = (r33 * 0)
			r33 = cos(r18)
			r18 = (r14 * r9)
			r14 = cos(r30)
			r9 = sin(r30)
			r30 = (r29 * r8)
			r29 = (r27 * 0.5)
			r8 = (r29 * (-1))
			r29 = (r27 * 0.5)
			r6 = (r29 * 0)
			K[16] = (r18 * D[3][2])
			r18 = (r27 * 0.5)
			r27 = (r18 * 0)
			r18 = fma(r13, r4, r27)
			K[19] = (r30 * D[3][4])
			K[18] = (r33 * r14)
			K[24] = (0.0 - r7)
			r30 = (r26 * r14)
			r27 = (r28 * r9)
			K[28] = (r33 * r26)
			r4 = (r26 * r9)
			r26 = (r28 * r14)
			K[7] = fma(r7, r30, r27)
			K[29] = (r33 * r9)
			K[9] = (r33 * r28)
			r28 = fma(r13, r11, r8)
			r11 = fma(r13, r1, r6)
			r6 = (0.0 - r26)
			K[11] = fma(r7, r4, r6)
			r6 = fma(r18, r10, r15)
			r18 = (0.0 - r4)
			K[30] = fma(r7, r26, r18)
			r18 = fma(r28, r10, r16)
			K[15] = fma(r7, r27, r30)
			r30 = (r6 * D[4][1])
			r27 = (r6 * D[6][1])
			r7 = fma(r11, r10, r3)
			r11 = (r6 * D[5][1])
			r6 = fma(r18, D[4][2], r30)
			r30 = fma(r18, D[5][2], r11)
			r11 = fma(r7, D[4][3], r6)
			r6 = fma(r18, D[6][2], r27)
			r27 = fma(r7, D[5][3], r30)
			K[10] = (r11 + D[4][4])
			r11 = fma(r7, D[6][3], r6)
			K[23] = (r27 + D[5][4])
			K[20] = (r11 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[16] * r6)
			r6 = (r5 * K[24])
			r9 = (K[19] * r7)
			r7 = fma(r8, K[18], r6)
			r6 = (r5 * K[28])
			r10 = fma(r8, K[7], r6)
			r6 = fma(K[29], r9, r7)
			r7 = (r5 * K[9])
			r11 = (0.0 * r5)
			r5 = fma(K[11], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[30], r7)
			r7 = (0.0 + r5)
			r5 = (r10 * K[22])
			r12 = fma(0.0, r8, r11)
			r11 = fma(K[15], r9, r6)
			r6 = fma(r7, K[13], r5)
			r5 = (r10 * K[17])
			r8 = fma(0.0, r9, r12)
			r9 = (0.0 + r11)
			r11 = (r10 * K[8])
			r10 = fma(r7, K[12], r5)
			r5 = fma(r9, K[27], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[26], r11)
			r11 = fma(r9, K[25], r10)
			r10 = fma(K[10], r6, r5)
			r5 = fma(r9, K[14], r8)
			r9 = fma(K[23], r6, r11)
			r11 = (r10 * W[0][1])
			r8 = (r10 * W[9][1])
			r7 = fma(K[20], r6, r5)
			r5 = (r10 * W[1][1])
			r6 = (r10 * W[2][1])
			r12 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r6)
			r6 = (r10 * W[3][1])
			r13 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[1][3], r8)
			r8 = fma(r7, W[2][3], r5)
			r5 = fma(r9, W[3][2], r6)
			r6 = (r13 + W[0][4])
			r13 = (r12 + W[9][4])
			r12 = (r11 + W[1][4])
			r11 = (r8 + W[2][4])
			r8 = fma(r7, W[3][3], r5)
			r5 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = (r11 + 0.20000000298023224)
			r11 = (r8 + W[3][4])
			r8 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r14)
			r12 = (r10 * W[11][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r6, W[7][3], r8)
			r8 = fma(r6, W[6][3], r5)
			r5 = fma(r9, W[11][2], r12)
			r12 = fma(r9, W[8][2], r14)
			r9 = fma(r11, W[7][4], r10)
			r10 = fma(r11, W[6][4], r8)
			r8 = (1.0 / r9)
			r9 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[8][3], r12)
			r12 = (r9 + W[11][4])
			r9 = (r5 + W[8][4])
			r5 = (r10 * r8)
			r8 = (r5 * r12)
			r2 = r9
			r4 = r13
			r1 = r8
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

