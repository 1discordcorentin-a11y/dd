-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_end__trail.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[11] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[12] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[27] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[11] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[25] = r2
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[19] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[26] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[23] = r2
			else
				K[23] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[19] = r2
			end
			if (not r9) then
				K[26] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r9)
			r12 = (r9 + r2)
			r11 = (r4 + r2)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = (r5 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r2 * 2.0)
			r7 = floor(r11)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r6 = (0.0 - r10)
			r10 = (r6 + r5)
			r5 = (r9 * 2.0)
			r6 = fma(r11, 2.8999995753169121, 1)
			r15 = floor(r5)
			r5 = fma(r11, 2.8999995753169121, 1)
			r16 = fma(r11, 2.8999995753169121, 1)
			r11 = (r3 + (-0.25999999046325684))
			r17 = (r8 * 0)
			r8 = fma(0.47368376472979806, r11, 1.4600000381469727)
			r18 = (r15 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(0.47368376472979806, r11, 1.4600000381469727)
			r20 = fma(0.47368376472979806, r11, 1.4600000381469727)
			r11 = (r3 + (-0.10000000149011612))
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = (r7 < 0.0)
			r22 = (r12 and 1.0 or 0.0)
			r12 = fma(1.0625005500624334, r11, 1.2899999618530273)
			r23 = (r7 > 0.0)
			r7 = (r23 and 1.0 or 0.0)
			r23 = fma(1.0625005500624334, r11, 1.2899999618530273)
			r24 = fma(1.0625005500624334, r11, 1.2899999618530273)
			r11 = (0.0 - r19)
			r19 = (r11 + r15)
			r15 = (r3 >= 0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.44999998807907104))
			r25 = (0.0 - r22)
			r22 = (r25 + r7)
			r25 = (r3 >= 0.10000000149011612)
			r7 = (r25 and 1.0 or 0.0)
			r25 = (r1 * (-0.036525840746621956))
			r26 = fma(r11, (-1), 1)
			r27 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r28 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r29 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r15 = fma(r11, (-1), 1)
			r30 = (0.0 - r7)
			r31 = fma(r11, r30, r11)
			r30 = fma(r17, 2.0, 0)
			r17 = exp2(r25)
			r25 = (r3 >= 0.25999999046325684)
			r32 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, 2.0, 0)
			r21 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = fma(r5, r31, r26)
			r5 = fma(r11, (-1), 1)
			r11 = fma(r6, r31, r15)
			r6 = (0.0 - r32)
			r15 = fma(r7, r6, r7)
			r6 = (r19 * 1)
			r19 = (r3 >= 0.44999998807907104)
			r7 = (r19 and 1.0 or 0.0)
			r19 = (r22 * 1)
			r22 = fma(r16, r31, r5)
			r5 = fma(r12, r15, r11)
			r12 = fma(r17, (-40.000038147009036), 40.000038147009036)
			r17 = (r10 * 1)
			r10 = (0.0 - r7)
			r11 = fma(r32, r10, r32)
			r32 = fma(r24, r15, r22)
			r22 = fma(r23, r15, r35)
			r23 = A.ScaleAttr[2]
			r15 = (r30 * r6)
			r35 = (r25 * r19)
			r24 = fma(r8, r11, r5)
			r8 = fma(r20, r11, r32)
			r20 = fma(r18, r11, r22)
			r22 = A.ScaleAttr[3]
			r18 = fma(r15, (-2.0), r30)
			r30 = A.ScaleAttr[4]
			r15 = (r6 * r13)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r5 = (r1 + D[2][4])
			r1 = fma(r35, (-2.0), r25)
			r25 = (r21 * r17)
			r35 = (r17 * r34)
			r17 = fma(r15, (-2.0), r13)
			r13 = (r19 * r33)
			r19 = (r5 * r5)
			r15 = (0.0 - r3)
			r10 = fma(r7, r15, r7)
			r7 = fma(r25, (-2.0), r21)
			r25 = fma(r35, (-2.0), r34)
			r35 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r19 * 0)
			r19 = fma(r27, r10, r24)
			r24 = fma(r28, r10, r20)
			r20 = fma(r29, r10, r8)
			r29 = fma(r35, 1.0471975803375244, r25)
			r25 = fma(r13, (-2.0), r33)
			r33 = fma(r2, 1.0471975803375244, r17)
			r17 = (r9 + (-0.5))
			r9 = (r4 * 0.5)
			r2 = (r9 * (-1))
			r9 = (r4 * 0.5)
			r13 = (r9 * 0)
			r9 = (r4 * 0.5)
			r4 = (r9 * 0)
			r9 = fma(r17, 6.2831854820251465, r25)
			r25 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r8 = fma(r3, 1.6599999666213989, r19)
			r19 = fma(r3, 1.6599999666213989, r24)
			r24 = fma(r18, r12, r33)
			r33 = fma(r7, r12, r29)
			r29 = fma(r3, 1.6599999666213989, r20)
			r20 = fma(r1, r12, r9)
			r1 = (r14 * r8)
			r8 = (r19 * r23)
			r23 = fma(r5, r6, r4)
			r4 = cos(r24)
			r6 = (r29 * r22)
			r22 = sin(r24)
			r24 = cos(r33)
			K[24] = (r8 * D[3][3])
			r8 = sin(r33)
			K[28] = (r1 * D[3][2])
			r1 = cos(r20)
			r33 = fma(r5, r32, r13)
			r13 = sin(r20)
			r20 = fma(r5, r11, r2)
			K[7] = (r6 * D[3][4])
			r6 = fma(r23, r30, r25)
			r23 = fma(r20, r30, r17)
			K[9] = (r24 * r22)
			K[8] = (0.0 - r8)
			r20 = (r22 * r1)
			r17 = (r22 * r13)
			r22 = (r4 * r1)
			K[10] = (r24 * r4)
			K[13] = (r24 * r1)
			r1 = (r4 * r13)
			K[29] = (r24 * r13)
			K[16] = fma(r8, r22, r17)
			r13 = (0.0 - r1)
			K[20] = fma(r8, r20, r13)
			r13 = (0.0 - r20)
			K[18] = fma(r8, r1, r13)
			K[17] = fma(r8, r17, r22)
			r8 = (r6 * D[4][1])
			r17 = fma(r33, r30, r35)
			r30 = (r6 * D[6][1])
			r33 = (r6 * D[5][1])
			r6 = fma(r23, D[4][2], r8)
			r8 = fma(r23, D[5][2], r33)
			r33 = fma(r17, D[4][3], r6)
			r6 = fma(r23, D[6][2], r30)
			r23 = fma(r17, D[5][3], r8)
			K[21] = (r33 + D[4][4])
			r33 = fma(r17, D[6][3], r6)
			K[15] = (r23 + D[5][4])
			K[14] = (r33 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.20000000298023224), r6)
			r6 = (K[24] * r5)
			r5 = (K[28] * r8)
			r8 = (K[7] * r7)
			r7 = (r6 * K[8])
			r9 = (r6 * K[9])
			r10 = (r6 * K[10])
			r11 = fma(r5, K[13], r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[16], r10)
			r10 = fma(K[29], r8, r11)
			r11 = fma(r5, K[20], r9)
			r9 = fma(0.0, r5, r7)
			r5 = fma(K[18], r8, r6)
			r6 = (0.0 + r10)
			r10 = fma(r8, K[17], r11)
			r11 = (0.0 + r5)
			r5 = (r6 * K[22])
			r7 = (r6 * K[30])
			r12 = fma(0.0, r8, r9)
			r8 = (0.0 + r10)
			r10 = fma(r11, K[12], r5)
			r5 = (r6 * K[11])
			r6 = fma(r11, K[27], r7)
			r7 = fma(r8, K[26], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r11, K[25], r5)
			r5 = fma(r8, K[23], r6)
			r6 = fma(K[21], r10, r7)
			r7 = fma(r8, K[19], r12)
			r8 = fma(K[15], r10, r5)
			r5 = (r6 * W[0][1])
			r12 = (r6 * W[1][1])
			r11 = fma(K[14], r10, r7)
			r7 = (r6 * W[2][1])
			r10 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r12)
			r12 = (r6 * W[3][1])
			r9 = (r6 * W[9][1])
			r13 = fma(r8, W[2][2], r7)
			r7 = fma(r11, W[0][3], r10)
			r10 = fma(r11, W[1][3], r5)
			r5 = fma(r8, W[3][2], r12)
			r12 = (r6 * W[8][1])
			r14 = fma(r8, W[9][2], r9)
			r9 = fma(r11, W[2][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r10 + W[1][4])
			r10 = fma(r11, W[3][3], r5)
			r5 = fma(r8, W[8][2], r12)
			r12 = (r9 + W[2][4])
			r9 = (r13 * W[7][1])
			r15 = (r13 * W[6][1])
			r13 = (r10 + W[3][4])
			r10 = fma(r11, W[9][3], r14)
			r14 = (r12 + 0.25)
			r12 = fma(r7, W[7][2], r9)
			r9 = fma(r11, W[8][3], r5)
			r5 = fma(r7, W[6][2], r15)
			r7 = (r6 * W[11][1])
			r6 = (r10 + W[9][4])
			r10 = fma(r14, W[7][3], r12)
			r2 = r6
			r6 = fma(r14, W[6][3], r5)
			r5 = fma(r8, W[11][2], r7)
			r8 = (r9 + W[8][4])
			r9 = fma(r13, W[7][4], r10)
			r3 = r8
			r8 = fma(r13, W[6][4], r6)
			r6 = (1.0 / r9)
			r9 = fma(r11, W[11][3], r5)
			r11 = (r9 + W[11][4])
			r4 = r11
			r9 = (r8 * r6)
			r6 = (r9 * r11)
			r1 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

