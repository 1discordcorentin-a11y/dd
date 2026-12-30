-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_hit__main_s.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = (D[9][1] * D[9][1])
			r4 = (K[5] + 0)
			r5 = (D[8][1] * D[8][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r1)
			r1 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[9][3], D[9][3], r7)
			r7 = (r2 * 0)
			r8 = mn(0.0, r2)
			r9 = fma(r4, 0.050000000000000003, r7)
			r4 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[8][3], D[8][3], r1)
			r1 = sqrt(r6)
			r7 = (r9 * 6.28318548)
			r10 = floor(r9)
			r11 = fma(D[10][3], D[10][3], r4)
			r4 = A.ScaleAttr[1]
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = sqrt(r5)
			r13 = cos(r7)
			r7 = sqrt(r11)
			r14 = (0.0 - r10)
			r10 = (r9 + r14)
			r14 = (r1 > 0.0)
			r1 = (r12 > 0.0)
			r12 = (r10 >= 0.5)
			r9 = (r12 and 1.0 or 0.0)
			r12 = fma(r13, 0.5, 0.5)
			r13 = r6
			r15 = r5
			r16 = r11
			if r14 then
				r17 = rsq(r6)
				r13 = r17
			end
			r17 = (r7 > 0.0)
			if r1 then
				r7 = rsq(r5)
				r15 = r7
			end
			r7 = fma(r10, (-0.029999999329447746), 1.0)
			r10 = fma(r12, (-0.029999999329447746), 1.0)
			r12 = fma(r9, (-0.029999999329447746), 0.029999999329447746)
			if r17 then
				r9 = rsq(r11)
				r16 = r9
			end
			r9 = (r10 * 1)
			r10 = abs(r7)
			r7 = (r10 + (-0.0))
			r10 = (r8 + r4)
			r8 = (0.0 - r12)
			r12 = (r8 + 1.0)
			if r14 then
				r8 = (r13 * D[9][1])
				r4 = r8
			else
				r4 = 0
			end
			K[26] = r4
			if r14 then
				r4 = (r13 * D[10][1])
				r8 = r4
			else
				r8 = 0
			end
			K[15] = r8
			if r1 then
				r8 = (r15 * D[8][2])
				r4 = r8
			else
				r4 = 0
			end
			r8 = fma(0, r7, r9)
			r9 = r8
			K[31] = r4
			if r1 then
				r4 = (r15 * D[9][2])
				r7 = r4
			else
				r7 = 0
			end
			r4 = abs(r12)
			r12 = (r4 + (-0.0))
			K[40] = r7
			if r1 then
				r7 = (r15 * D[10][2])
				r15 = r7
			else
				r15 = 0
			end
			K[14] = r15
			if r17 then
				r15 = (r16 * D[8][3])
				r7 = r15
			else
				r7 = 0
			end
			K[43] = r7
			if r17 then
				r7 = (r16 * D[9][3])
				r15 = r7
			else
				r15 = 0
			end
			K[8] = r15
			if r17 then
				r15 = (r16 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			K[30] = r16
			if (not r14) then
				K[15] = 0
			end
			r16 = fma(0, r12, r8)
			if r14 then
				r8 = (r13 * D[8][1])
				r9 = r8
			end
			K[35] = r9
			if (not r14) then
				K[26] = 0
			end
			if (not r14) then
				K[35] = 0
			end
			if (not r1) then
				K[14] = 0
			end
			if (not r1) then
				K[40] = 0
			end
			if (not r1) then
				K[31] = 0
			end
			if (not r17) then
				K[30] = 0
			end
			if (not r17) then
				K[8] = 0
			end
			if (not r17) then
				K[43] = 0
			end
			r17 = (1.0 / r3)
			r3 = (K[5] * r17)
			r17 = A.RandomAttr[2]
			r1 = A.RandomAttr[3]
			r14 = (r2 + r17)
			r9 = (r17 + r1)
			r8 = (r2 + r1)
			r13 = fma(r14, 0.5, (-0.5))
			r14 = fma(r9, 0.5, (-0.5))
			r9 = fma(r8, 0.5, (-0.5))
			r8 = (r2 * 2.0)
			r12 = floor(r8)
			r8 = (r12 < 0.0)
			r15 = (r8 and 1.0 or 0.0)
			r8 = (r12 > 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.15999999642372131))
			r7 = (r17 * 2.0)
			r4 = (0.0 - r15)
			r15 = (r4 + r12)
			r12 = (r1 * 2.0)
			r4 = floor(r7)
			r7 = (r3 + 0)
			r11 = floor(r12)
			r12 = fma(6.6198336434430427, r8, 0.86742997169494629)
			r5 = fma(9.3590832011269249, r8, 0.86742997169494629)
			r6 = fma(9.3590832011269249, r8, 0.86742997169494629)
			r8 = fma(r7, 2.3968749284045758, 0.48392999172210693)
			r18 = fma(r7, 2.3968749284045758, 0.48392999172210693)
			r19 = fma(r7, 2.3968749284045758, 0.48392999172210693)
			r7 = (r3 + (-0.5899999737739563))
			r20 = (r3 + (-0.72000002861022949))
			r21 = fma(1.4783843846900491, r7, 1.0638999938964844)
			r22 = fma(0, r7, 1.2560900449752808)
			r23 = fma(1.4783843846900491, r7, 1.0638999938964844)
			r7 = (r4 < 0.0)
			r24 = (r7 and 1.0 or 0.0)
			r7 = (r11 < 0.0)
			r25 = (r7 and 1.0 or 0.0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r4 > 0.0)
			r4 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0)
			r26 = (r7 and 1.0 or 0.0)
			r7 = fma(r20, (-4.4860363332921773), 1.2560900449752808)
			r27 = (0.0 - r25)
			r25 = (r27 + r11)
			r27 = fma(r20, (-4.4860363332921773), 1.2560900449752808)
			r11 = fma(r20, (-4.4860363332921773), 1.2560900449752808)
			r20 = (0.0 - r24)
			r24 = (r20 + r4)
			r4 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = (r3 >= 0.15999999642372131)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (r13 * 0)
			r13 = (r3 + (-0.2800000011920929))
			r31 = fma(r26, (-0.48392999172210693), 0.48392999172210693)
			r32 = fma(r26, (-0.48392999172210693), 0.48392999172210693)
			r33 = fma(r26, (-0.48392999172210693), 0.48392999172210693)
			r34 = (0.0 - r30)
			r35 = fma(r26, r34, r26)
			r34 = (r14 * 0)
			r14 = (r3 >= 0.2800000011920929)
			r26 = (r14 and 1.0 or 0.0)
			r14 = fma((-1.9287422563224912), r13, 1.661810040473938)
			r36 = fma((-2.3691290981922197), r13, 1.9905200004577637)
			r37 = fma((-2.9890970597314541), r13, 1.9905200004577637)
			r13 = fma(r8, r35, r31)
			r8 = (r9 * 0)
			r9 = fma(r18, r35, r32)
			r18 = (0.0 - r26)
			r32 = fma(r30, r18, r30)
			r18 = (r15 * 0)
			r15 = fma(r29, 2.0, 0)
			r29 = fma(r34, 2.0, 0)
			r34 = (r25 * 0)
			r25 = A.ScaleAttr[3]
			r30 = (r3 >= 0.5899999737739563)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(r8, 2.0, 0)
			r8 = fma(r19, r35, r33)
			r33 = fma(r5, r32, r9)
			r5 = (r24 * 0)
			r24 = fma(r12, r32, r13)
			r12 = A.ScaleAttr[2]
			r13 = (0.0 - r31)
			r9 = fma(r26, r13, r26)
			r26 = (r30 * r18)
			r13 = (r18 * r28)
			r18 = fma(r6, r32, r8)
			r32 = A.ScaleAttr[4]
			r8 = (r15 * r5)
			r6 = fma(r14, r9, r24)
			r14 = fma(r26, (-2.0), r30)
			r26 = fma(r13, (-2.0), r28)
			r28 = fma(r36, r9, r33)
			r33 = fma(r37, r9, r18)
			K[36] = A.LocalVecAttr[1]
			K[21] = A.LocalVecAttr[2]
			K[20] = A.LocalVecAttr[3]
			r18 = fma(r8, (-2.0), r15)
			r8 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r37 = (r5 * r4)
			r5 = (K[5] + D[2][4])
			r36 = (r29 * r34)
			r13 = (r3 >= 0.72000002861022949)
			r30 = (r13 and 1.0 or 0.0)
			r13 = (r1 + (-0.5))
			r1 = (r34 * r20)
			r34 = fma(r37, (-2.0), r4)
			r4 = fma(r36, (-2.0), r29)
			r36 = (0.0 - r30)
			r29 = fma(r31, r36, r31)
			r31 = fma(r13, 6.2831854820251465, r26)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r1, (-2.0), r20)
			r1 = (r17 + (-0.5))
			r17 = fma(r21, r29, r6)
			r6 = fma(r22, r29, r28)
			r28 = fma(r23, r29, r33)
			r29 = (r2 + (-0.5))
			r2 = (0.0 - r3)
			r33 = fma(r30, r2, r30)
			r30 = (r5 * (-0.15200313166341733))
			r2 = exp2(r30)
			r30 = fma((-9.4912190572137671), r2, 9.4912190572137671)
			r2 = (0.0 - r30)
			r30 = (r5 + r2)
			r2 = (r30 * 9.9999976158147774)
			r30 = (r2 * 0)
			r2 = (r30 * 0)
			r23 = (r30 * (-1))
			r22 = (r30 * 0)
			r30 = (r5 * (-0.15200313166341733))
			r5 = exp2(r30)
			r30 = fma(r5, (-9.9999976158147774), 9.9999976158147774)
			r5 = fma(r29, 0, r34)
			r34 = fma(r27, r33, r6)
			r6 = fma(r11, r33, r28)
			r11 = fma(r1, 6.2831854820251465, r13)
			r13 = fma(r7, r33, r17)
			r17 = fma(r30, K[21], r23)
			r23 = fma(r18, K[5], r5)
			r18 = fma(r3, 0, r34)
			r34 = fma(r30, K[36], r2)
			r2 = fma(r14, K[5], r31)
			r31 = fma(r4, K[5], r11)
			r4 = fma(r30, K[20], r22)
			r30 = fma(r3, 0, r13)
			r13 = (r18 * r12)
			r18 = fma(r3, 0, r6)
			r3 = fma(r34, r32, r8)
			r8 = fma(r17, r32, r15)
			r15 = fma(r4, r32, r9)
			r32 = (r10 * r30)
			r30 = (r16 * r13)
			r13 = (r18 * r25)
			r18 = cos(r2)
			r25 = cos(r23)
			r10 = (r3 * D[6][1])
			r9 = sin(r23)
			r23 = (r3 * D[4][1])
			r6 = sin(r31)
			r12 = (r3 * D[5][1])
			r3 = cos(r31)
			K[12] = (r30 * D[3][3])
			K[45] = sin(r2)
			r2 = (r16 * r32)
			r32 = (r16 * r13)
			r16 = fma(r8, D[6][2], r10)
			r10 = fma(r8, D[4][2], r23)
			r23 = fma(r8, D[5][2], r12)
			K[17] = (r2 * D[3][2])
			r2 = (K[5] < 0.0010000000474974513)
			K[19] = (r25 * r18)
			K[18] = (r18 * r9)
			r12 = (r25 * r6)
			r8 = (r25 * r3)
			r25 = (r9 * r3)
			K[22] = (r18 * r3)
			K[23] = (r18 * r6)
			r18 = (r9 * r6)
			K[24] = (r32 * D[3][4])
			K[38] = (0.0 - K[45])
			r32 = fma(r15, D[4][3], r10)
			K[25] = fma(K[45], r8, r18)
			r10 = fma(r15, D[6][3], r16)
			r16 = fma(r15, D[5][3], r23)
			K[27] = fma(K[45], r18, r8)
			r8 = (0.0 - r12)
			K[28] = fma(K[45], r25, r8)
			r8 = (0.0 - r25)
			K[29] = fma(K[45], r12, r8)
			K[41] = (r32 + D[4][4])
			K[44] = (r10 + D[6][4])
			K[42] = (r16 + D[5][4])
			K[39] = (0.0 - K[41])
			r16 = (K[5] * (-0.15200313166341733))
			r10 = exp2(r16)
			r16 = fma((-9.4912190572137671), r10, 9.4912190572137671)
			r10 = (0.0 - r16)
			r16 = (K[5] + r10)
			r10 = (r16 * 9.9999976158147774)
			r16 = (r10 * 0)
			r10 = (r16 * 0)
			r32 = (r16 * (-1))
			r12 = (r16 * 0)
			r16 = (K[5] * (-0.15200313166341733))
			r8 = exp2(r16)
			r16 = fma(r8, (-9.9999976158147774), 9.9999976158147774)
			r8 = fma(r16, K[21], r32)
			r32 = fma(r16, K[36], r10)
			K[46] = (0.0 - K[42])
			r10 = fma(r16, K[20], r12)
			K[34] = r32
			K[33] = r8
			K[32] = r10
			if r2 then
				r2 = (K[36] * K[36])
				r10 = fma(K[21], K[21], r2)
				r2 = fma(K[20], K[20], r10)
				r10 = rsq(r2)
				r2 = (r10 * K[21])
				r8 = (r10 * K[36])
				r32 = (r10 * K[20])
				r10 = fma(r2, (-0.0010000000474974513), r17)
				r2 = fma(r8, (-0.0010000000474974513), r34)
				r8 = fma(r32, (-0.0010000000474974513), r4)
				K[34] = r2
				K[33] = r10
				K[32] = r8
			end
			r8 = (0.0 - K[34])
			r10 = (r34 + r8)
			K[16] = (0.0 - K[44])
			r8 = (0.0 - K[33])
			r34 = (r17 + r8)
			r8 = (r10 * D[6][1])
			r17 = (r10 * D[5][1])
			r2 = (r10 * D[4][1])
			r10 = (0.0 - K[32])
			K[13] = (r4 + r10)
			r10 = fma(r34, D[6][2], r8)
			r8 = fma(r34, D[5][2], r17)
			r17 = fma(r34, D[4][2], r2)
			K[11] = fma(K[13], D[6][3], r10)
			r10 = fma(K[13], D[5][3], r8)
			r8 = fma(K[13], D[4][3], r17)
			K[37] = (0.0 + K[11])
			K[9] = (0.0 + r10)
			K[10] = (0.0 + r8)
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = K[14]
			r6 = px
			r7 = py
			r8 = pz
			r9 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r7)
			r7 = nx
			r10 = ny
			r11 = nz
			r12 = (K[12] * r6)
			r6 = (K[17] * r9)
			r9 = (r12 * K[38])
			r13 = (r12 * K[19])
			r14 = (K[24] * r8)
			r8 = fma(r6, K[22], r9)
			r9 = (r12 * K[18])
			r15 = fma(r6, K[25], r13)
			r13 = fma(K[23], r14, r8)
			r8 = (0.0 - r10)
			r16 = (K[45] * r8)
			r8 = (K[19] * r10)
			r17 = (K[18] * r10)
			r10 = fma(r6, K[28], r9)
			r9 = fma(K[29], r14, r15)
			r15 = (0.0 + r13)
			r13 = (0.0 * r12)
			r12 = fma(K[25], r7, r8)
			r8 = fma(K[22], r7, r16)
			r16 = fma(K[27], r14, r10)
			r10 = (0.0 + r9)
			r9 = (r15 * K[15])
			r18 = (r15 * K[35])
			r19 = (r15 * K[26])
			r15 = fma(0.0, r6, r13)
			r6 = (0.0 + r16)
			r16 = fma(K[28], r7, r17)
			r7 = fma(r10, K[14], r9)
			r9 = fma(r10, K[31], r18)
			r18 = fma(r10, K[40], r19)
			r19 = fma(0.0, r14, r15)
			r15 = fma(r6, K[30], r7)
			r7 = fma(r6, K[43], r9)
			r9 = fma(r6, K[8], r18)
			r18 = (r19 + 1.0)
			r19 = fma(K[23], r11, r8)
			r8 = fma(K[29], r11, r12)
			r12 = fma(K[41], r18, r7)
			r7 = fma(K[27], r11, r16)
			r11 = fma(K[44], r18, r15)
			r15 = fma(K[42], r18, r9)
			r18 = r12
			r9 = r15
			r16 = r11
			r6 = (K[39] + r12)
			r14 = (K[46] + r15)
			r10 = (r6 * r6)
			r17 = (r19 * K[35])
			r13 = (K[16] + r11)
			r20 = fma(r14, r14, r10)
			r10 = (r19 * K[26])
			r19 = fma(r13, r13, r20)
			r20 = sqrt(r19)
			r21 = fma(r8, K[31], r17)
			r17 = fma(r8, K[40], r10)
			r10 = fma(r7, K[43], r21)
			r21 = fma(r7, K[8], r17)
			r7 = (r20 > 0.0)
			r20 = K[13]
			r17 = K[11]
			r8 = r10
			r10 = r21
			r21 = K[10]
			r22 = K[9]
			if r7 then
				r7 = (0.0 < D[2][4])
				if r7 then
					r5 = D[2][4]
				end
				if r7 then
					r23 = (1.0 / r5)
					r20 = r23
				end
				if r7 then
					r23 = (K[10] * r20)
					r17 = r23
				end
				r23 = r17
				if r7 then
					r17 = (K[9] * r20)
					r8 = r17
				end
				r17 = r8
				if r7 then
					r8 = (K[37] * r20)
					r10 = r8
				end
				r8 = K[37]
				r20 = r10
				if (not r7) then
					r7 = (K[5] + 1.0)
					r10 = ((-0.15200313166341733) * r7)
					r5 = exp2(r10)
					r10 = fma((-9.4912190572137671), r5, 9.4912190572137671)
					r5 = (0.0 - r10)
					r10 = (r7 + r5)
					r5 = (r10 * 9.9999976158147774)
					r10 = (r5 * 0)
					r5 = (r10 * 0)
					r24 = (r10 * (-1))
					r25 = (r10 * 0)
					r10 = ((-0.15200313166341733) * r7)
					r7 = exp2(r10)
					r10 = fma(r7, (-9.9999976158147774), 9.9999976158147774)
					r7 = fma(r10, K[36], r5)
					r5 = fma(r10, K[21], r24)
					r24 = fma(r10, K[20], r25)
					r10 = (0.0 - K[34])
					r25 = (r7 + r10)
					r10 = (0.0 - K[33])
					r7 = (r5 + r10)
					r10 = (0.0 - K[32])
					r5 = (r24 + r10)
					r10 = (r25 * D[4][1])
					r24 = (r25 * D[5][1])
					r26 = (r25 * D[6][1])
					r25 = fma(r7, D[4][2], r10)
					r10 = fma(r7, D[5][2], r24)
					r24 = fma(r7, D[6][2], r26)
					r7 = fma(r5, D[4][3], r25)
					r25 = fma(r5, D[5][3], r10)
					r10 = fma(r5, D[6][3], r24)
					r5 = (0.0 + r7)
					r7 = (0.0 + r25)
					r25 = (0.0 + r10)
					r21 = r5
					r22 = r7
					r8 = r25
					r23 = r5
					r17 = r7
					r20 = r25
				end
				r25 = (r21 * r21)
				r7 = rsq(r19)
				r19 = fma(r22, r22, r25)
				r25 = fma(r8, r8, r19)
				r19 = (r6 * r7)
				r6 = sqrt(r25)
				r5 = (r14 * r7)
				r14 = (r13 * r7)
				r13 = (r6 > 0.0)
				if r13 then
					r13 = rsq(r25)
					r25 = (r13 * r21)
					r21 = (r13 * r22)
					r22 = (r19 * r25)
					r19 = (r13 * r8)
					r8 = fma(r5, r21, r22)
					r5 = (r23 * 3)
					r23 = fma(r14, r19, r8)
					r8 = (r17 * 3)
					r17 = (r20 * 3)
					r20 = fma(r23, r5, r12)
					r12 = fma(r23, r8, r15)
					r15 = fma(r23, r17, r11)
					r18 = r20
					r9 = r12
					r16 = r15
				end
			end
			r15 = (r18 * W[0][1])
			r12 = (r18 * W[2][1])
			r20 = (r18 * W[1][1])
			r17 = (r18 * W[11][1])
			r23 = (r18 * W[9][1])
			r11 = fma(r9, W[0][2], r15)
			r15 = fma(r9, W[2][2], r12)
			r12 = fma(r9, W[1][2], r20)
			r20 = (r18 * W[3][1])
			r8 = (r18 * W[8][1])
			r18 = fma(r9, W[11][2], r17)
			r17 = fma(r16, W[0][3], r11)
			r11 = fma(r16, W[2][3], r15)
			r15 = fma(r16, W[1][3], r12)
			r12 = fma(r9, W[3][2], r20)
			r20 = fma(r9, W[8][2], r8)
			r8 = fma(r16, W[11][3], r18)
			r18 = (r17 + W[0][4])
			r17 = (r11 + W[2][4])
			r11 = (r15 + W[1][4])
			r15 = fma(r16, W[3][3], r12)
			r12 = fma(r16, W[8][3], r20)
			r20 = (r8 + W[11][4])
			r8 = (r18 * W[7][1])
			r5 = (r17 + 0.30000001192092896)
			r17 = (r18 * W[6][1])
			r18 = (r15 + W[3][4])
			r15 = (r12 + W[8][4])
			r12 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r17)
			r17 = fma(r5, W[7][3], r12)
			r12 = fma(r5, W[6][3], r8)
			r5 = fma(r9, W[9][2], r23)
			r9 = fma(r18, W[7][4], r17)
			r17 = (1.0 / r9)
			r9 = fma(r18, W[6][4], r12)
			r18 = fma(r16, W[9][3], r5)
			r16 = (r18 + W[9][4])
			r18 = (r9 * r17)
			r9 = (r18 * r20)
			r4 = r15
			r2 = r16
			r1 = r9
			r3 = r20
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

