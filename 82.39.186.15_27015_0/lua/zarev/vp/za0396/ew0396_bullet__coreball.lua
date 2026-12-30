-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__coreball.lua
local H = ...
local abs = H.abs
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[4] then
			r2 = (r3 * 5.0)
			K[29] = f2i(r2)
		else
			K[29] = 0
		end
		if (not K[5]) then
		else
			r2 = A.RandomAttr[1]
			r3 = (r1 + 0)
			r4 = A.ScaleAttr[1]
			r5 = (r2 * 0)
			r6 = mn(0.0, r2)
			r7 = fma(r3, 0.125, r5)
			r5 = (D[8][1] * D[8][1])
			r3 = (r6 + (-0.0))
			r6 = clamp(r3, 0.0, 1.0)
			r3 = (D[10][1] * D[10][1])
			r8 = fma(D[8][2], D[8][2], r5)
			r5 = (D[9][1] * D[9][1])
			r9 = fma(D[10][2], D[10][2], r3)
			r3 = fma(D[8][3], D[8][3], r8)
			r8 = sqrt(r3)
			r10 = fma(D[9][2], D[9][2], r5)
			r5 = floor(r7)
			r11 = (r7 * 6.28318548)
			r12 = (r6 + r4)
			r6 = fma(D[9][3], D[9][3], r10)
			r10 = sqrt(r6)
			r13 = cos(r11)
			r11 = (r8 > 0.0)
			r8 = (0.0 - r5)
			r5 = (r7 + r8)
			r7 = fma(D[10][3], D[10][3], r9)
			r9 = sqrt(r7)
			r8 = (r10 > 0.0)
			r10 = r3
			r14 = r6
			r15 = r7
			r16 = r4
			if r11 then
				r4 = rsq(r3)
				r10 = r4
			end
			r4 = fma(r13, 0.5, 0.5)
			r13 = (r5 >= 0.5)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r5, (-0.10000000149011612), 1.0)
			if r8 then
				r5 = rsq(r6)
				r14 = r5
			end
			r5 = (r9 > 0.0)
			r9 = fma(r4, (-0.10000000149011612), 1.0)
			r4 = fma(r3, (-0.10000000149011612), 0.10000000149011612)
			r3 = abs(r13)
			r13 = (r3 + (-0.0))
			r3 = r13
			if r11 then
				r6 = (r10 * D[8][1])
				r17 = r6
			else
				r17 = 0
			end
			K[17] = r17
			if r5 then
				r17 = rsq(r7)
				r15 = r17
			end
			r17 = (r9 * 1)
			r9 = (0.0 - r4)
			r4 = (r9 + 1.0)
			if r11 then
				r9 = (r10 * D[9][1])
				r7 = r9
			else
				r7 = 1
			end
			K[10] = r7
			if r11 then
				r7 = (r10 * D[10][1])
				K[30] = r7
			else
				K[30] = 0
			end
			if r8 then
				r7 = (r14 * D[8][2])
				r16 = r7
			end
			K[7] = r16
			if r8 then
				r16 = (r14 * D[9][2])
				r7 = r16
			else
				r7 = 0
			end
			r16 = fma(0, r13, r17)
			r17 = abs(r4)
			r4 = (r17 + (-0.0))
			r17 = r4
			K[25] = r7
			if r8 then
				r7 = (r14 * D[10][2])
				r14 = r7
			else
				r14 = 0.10000000149011612
			end
			K[19] = r14
			if (not r11) then
				K[10] = 0
			end
			if r5 then
				r14 = (r15 * D[8][3])
				r7 = r14
			else
				r7 = 1
			end
			K[11] = r7
			if r5 then
				r7 = (r15 * D[9][3])
				r3 = r7
			end
			K[13] = r3
			if (not r11) then
				K[17] = 0
			end
			r11 = fma(0, r4, r16)
			if r5 then
				r4 = (r15 * D[10][3])
				r17 = r4
			end
			K[22] = r17
			if (not r8) then
				K[19] = 0
			end
			if (not r8) then
				K[25] = 0
			end
			if (not r8) then
				K[7] = 0
			end
			if (not r5) then
				K[22] = 0
			end
			if (not r5) then
				K[13] = 0
			end
			if (not r5) then
				K[11] = 0
			end
			r5 = (r2 * 0)
			r8 = fma(r5, 15, r1)
			r5 = (r8 * 0.066666666666666666)
			r8 = floor(r5)
			r17 = (0.0 - r8)
			r8 = (r5 + r17)
			r17 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r4 = (r2 + r17)
			r15 = (r17 + r5)
			r16 = (r2 + r5)
			r3 = fma(r4, 0.5, (-0.5))
			r4 = fma(r15, 0.5, (-0.5))
			r15 = fma(r16, 0.5, (-0.5))
			r16 = (r2 * 2.0)
			r7 = floor(r16)
			r16 = (r7 < 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r7 > 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r14)
			r14 = (r16 + r7)
			r7 = (r17 * 2.0)
			r16 = floor(r7)
			r7 = (r5 * 2.0)
			r13 = floor(r7)
			r7 = (r8 + (-0.17000000178813934))
			r10 = (r8 + 0)
			r9 = (r4 * 0)
			r4 = (r3 * 0)
			r3 = fma(0, r7, 1)
			r6 = fma((-0.39130422670133841), r7, 0.75999999046325684)
			r18 = fma(0.52173914170220104, r7, 0.87999999523162842)
			r7 = (r8 + (-0.62000000476837158))
			r19 = fma(r10, 0, 1)
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r10, (-1.4117647471312418), 1)
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = (r8 + (-0.8399999737739563))
			r23 = (r13 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(0, r7, 1)
			r25 = (r13 > 0.0)
			r13 = (r25 and 1.0 or 0.0)
			r25 = fma(0.90909098298097502, r7, 0.75999999046325684)
			r26 = fma((-0.86363647447146252), r7, 1)
			r7 = fma(r10, 0.2352942413937249, 0.8399999737739563)
			r10 = fma(r22, 0, 1)
			r27 = fma(r22, 0.2500000931322422, 0.95999997854232788)
			r28 = fma(r22, 0.18749979045245505, 0.81000000238418579)
			r22 = (0.0 - r21)
			r21 = (r22 + r16)
			r22 = (0.0 - r24)
			r24 = (r22 + r13)
			r13 = (r15 * 0)
			r15 = (r8 + (-0.40000000596046448))
			r22 = fma(r9, 2.0, 0)
			r9 = (r8 >= 0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r8 >= 0.17000000178813934)
			r29 = (r9 and 1.0 or 0.0)
			r9 = fma(r4, 2.0, 0)
			r4 = fma(r13, 2.0, 0)
			r13 = fma(0, r15, 1)
			r30 = fma(r16, (-1), 1)
			r31 = (0.0 - r29)
			r32 = fma(r16, r31, r16)
			r31 = fma(0.40909079209832055, r15, 0.67000001668930054)
			r33 = fma(0, r15, 1)
			r15 = fma(r16, (-1), 1)
			r34 = fma(r19, r32, r30)
			r19 = fma(r20, r32, r15)
			r20 = fma(r16, (-0.8399999737739563), 0.8399999737739563)
			r16 = fma(r7, r32, r20)
			r20 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r15 = (r14 * 0)
			r14 = (r8 >= 0.40000000596046448)
			r30 = (r14 and 1.0 or 0.0)
			r14 = (r24 * 0)
			r24 = (r4 * r15)
			r35 = (0.0 - r30)
			r36 = fma(r29, r35, r29)
			r35 = (r21 * 0)
			r21 = fma(r24, (-2.0), r4)
			r4 = fma(r3, r36, r34)
			r3 = fma(r6, r36, r19)
			r19 = fma(r18, r36, r16)
			r16 = (r8 >= 0.62000000476837158)
			r36 = (r16 and 1.0 or 0.0)
			r16 = (r15 * r32)
			r15 = (0.0 - r36)
			r18 = fma(r30, r15, r30)
			r30 = (r9 * r35)
			r15 = (r35 * r20)
			r35 = fma(r16, (-2.0), r32)
			r16 = (r22 * r14)
			r32 = fma(r31, r18, r3)
			r3 = fma(r13, r18, r4)
			r4 = fma(r15, (-2.0), r20)
			r20 = (r14 * r7)
			r14 = fma(r33, r18, r19)
			r19 = fma(r16, (-2.0), r22)
			r22 = (r5 + (-0.5))
			r5 = fma(r30, (-2.0), r9)
			r30 = (r1 + D[2][4])
			r9 = fma(r20, (-2.0), r7)
			r7 = fma(r22, 0, r35)
			r22 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r16 = (r8 >= 0.8399999737739563)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r30 * r30)
			r33 = (0.0 - r18)
			r15 = fma(r36, r33, r36)
			r33 = (r16 * 0)
			r16 = fma(r23, r15, r3)
			r3 = fma(r25, r15, r32)
			r25 = fma(r26, r15, r14)
			r14 = (r33 * 0.5)
			r15 = (r14 * 0)
			r14 = (r33 * 0.5)
			r26 = (r14 * (-1))
			r14 = (r2 + (-0.5))
			r2 = (r33 * 0.5)
			r33 = (r2 * 0)
			r2 = fma(r14, 0, r4)
			r4 = fma(r21, r1, r7)
			r7 = A.ScaleAttr[4]
			r21 = (r17 + (-0.5))
			r17 = (r8 >= 1)
			r8 = (r17 and 1.0 or 0.0)
			r17 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r23 = fma(r21, 0, r9)
			r9 = fma(r30, r22, r33)
			r33 = fma(r30, r35, r15)
			r15 = (0.0 - r8)
			r35 = fma(r18, r15, r18)
			r18 = fma(r28, r35, r25)
			r28 = fma(r30, r20, r26)
			r20 = fma(r27, r35, r3)
			r27 = fma(r10, r35, r16)
			r10 = fma(r5, r1, r2)
			r2 = fma(r28, r7, r32)
			r32 = fma(r9, r7, r17)
			r17 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r28 = fma(r33, r7, r14)
			r14 = fma(r19, r1, r23)
			r19 = fma(r8, 1, r27)
			r27 = fma(r8, 1, r20)
			r20 = fma(r8, 0.8399999737739563, r18)
			r18 = (r12 * r19)
			r12 = (r27 * r17)
			r27 = (r20 * r9)
			r20 = (r32 * D[6][1])
			r9 = (r32 * D[4][1])
			r17 = (r32 * D[5][1])
			r32 = (r11 * r12)
			r12 = (r11 * r27)
			r27 = (r11 * r18)
			r18 = cos(r4)
			K[9] = sin(r4)
			r4 = fma(r28, D[6][2], r20)
			r20 = sin(r10)
			r11 = cos(r10)
			r10 = fma(r28, D[4][2], r9)
			r9 = cos(r14)
			r19 = fma(r28, D[5][2], r17)
			r28 = sin(r14)
			K[6] = (r27 * D[3][2])
			K[23] = (r18 * r20)
			r27 = (r20 * r9)
			r14 = (r20 * r28)
			K[21] = (r18 * r11)
			r20 = (r11 * r28)
			r17 = (r11 * r9)
			r11 = fma(r2, D[6][3], r4)
			r4 = fma(r2, D[4][3], r10)
			r10 = fma(r2, D[5][3], r19)
			r2 = (0.0 - r20)
			K[16] = fma(K[9], r27, r2)
			K[27] = (r18 * r9)
			K[24] = (r12 * D[3][4])
			K[20] = fma(K[9], r17, r14)
			K[18] = (r32 * D[3][3])
			r32 = (0.0 - r27)
			r27 = fma(K[9], r20, r32)
			r20 = fma(K[9], r14, r17)
			r17 = (r18 * r28)
			K[28] = (0.0 - r17)
			K[26] = (0.0 - r27)
			K[14] = (r4 + D[4][4])
			K[15] = (0.0 - r20)
			K[12] = (r10 + D[5][4])
			K[8] = (r11 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[4] then
			r1 = i2f(K[29])
		end
		if (not K[5]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[6] * r8)
			r8 = (K[24] * r7)
			r7 = (K[18] * r5)
			r5 = (K[23] * r8)
			r9 = fma(r6, K[16], r5)
			r5 = (0.0 - r8)
			r10 = (K[9] * r5)
			r5 = (K[21] * r8)
			r11 = (0.0 * r8)
			r8 = fma(r6, K[27], r10)
			r10 = fma(r6, K[20], r5)
			r5 = fma(0.0, r6, r11)
			r6 = fma(r7, K[28], r8)
			r8 = fma(r7, K[26], r10)
			r10 = (0.0 - r7)
			r11 = fma(0.0, r10, r5)
			r5 = (0.0 + r6)
			r6 = fma(r7, K[15], r9)
			r9 = (0.0 + r8)
			r8 = (r5 * K[10])
			r7 = (r5 * K[17])
			r10 = (0.0 + r6)
			r6 = (r5 * K[30])
			r5 = fma(r9, K[25], r8)
			r8 = fma(r9, K[7], r7)
			r7 = fma(r10, K[11], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r9, K[19], r6)
			r9 = fma(r10, K[13], r5)
			r5 = fma(K[14], r8, r7)
			r7 = fma(r10, K[22], r11)
			r11 = fma(K[12], r8, r9)
			r9 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r6 = fma(K[8], r8, r7)
			r7 = fma(r11, W[0][2], r9)
			r9 = (r5 * W[2][1])
			r8 = fma(r11, W[1][2], r10)
			r10 = fma(r6, W[0][3], r7)
			r7 = fma(r11, W[2][2], r9)
			r9 = fma(r6, W[1][3], r8)
			r8 = (r10 + W[0][4])
			r10 = fma(r6, W[2][3], r7)
			r7 = (r9 + W[1][4])
			r9 = (r10 + W[2][4])
			r10 = (r5 * W[3][1])
			r12 = (r8 * W[7][1])
			r13 = fma(r11, W[3][2], r10)
			r10 = (r8 * W[6][1])
			r8 = (r9 + 0.20000000298023224)
			r9 = fma(r7, W[7][2], r12)
			r12 = fma(r6, W[3][3], r13)
			r13 = fma(r7, W[6][2], r10)
			r10 = fma(r8, W[7][3], r9)
			r9 = (r12 + W[3][4])
			r12 = fma(r8, W[6][3], r13)
			r13 = (r5 * W[11][1])
			r8 = fma(r9, W[7][4], r10)
			r10 = (1.0 / r8)
			r8 = (r5 * W[8][1])
			r7 = (r5 * W[9][1])
			r5 = fma(r11, W[11][2], r13)
			r13 = fma(r9, W[6][4], r12)
			r12 = fma(r11, W[8][2], r8)
			r8 = fma(r11, W[9][2], r7)
			r11 = fma(r6, W[11][3], r5)
			r5 = (r13 * r10)
			r13 = (r11 + W[11][4])
			r11 = fma(r6, W[8][3], r12)
			r12 = fma(r6, W[9][3], r8)
			r6 = (r5 * r13)
			r5 = (r11 + W[8][4])
			r11 = (r12 + W[9][4])
			r3 = r5
			r4 = r11
			r1 = r6
			r2 = r13
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

