-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__ring.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[28] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[10] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[28] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r3 + (-0.17000000178813934))
			r6 = (r3 + 0)
			r13 = fma(0.72604558577112399, r10, 0.7044299840927124)
			r14 = fma(0.72604558577112399, r10, 0.7044299840927124)
			r15 = fma(0.72604558577112399, r10, 0.7044299840927124)
			r10 = (r9 < 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.38999998569488525))
			r17 = (r9 > 0.0)
			r9 = (r17 and 1.0 or 0.0)
			r17 = fma(r6, 1.5418234831253557, 0.44231998920440674)
			r18 = fma(r6, 1.5418234831253557, 0.44231998920440674)
			r19 = fma(r6, 1.5418234831253557, 0.44231998920440674)
			r6 = (r11 * 2.0)
			r20 = floor(r6)
			r6 = (0.0 - r16)
			r16 = (r6 + r9)
			r9 = (r2 * 2.0)
			r6 = floor(r9)
			r9 = (r3 >= 0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, 0.3802856807733106, 0.86416000127792358)
			r22 = fma(r10, 0.3802856807733106, 0.86416000127792358)
			r23 = fma(r10, 0.3802856807733106, 0.86416000127792358)
			r10 = (r3 >= 0.17000000178813934)
			r24 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.67000001668930054))
			r25 = (r6 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, (-0.44231998920440674), 0.44231998920440674)
			r27 = (r6 > 0.0)
			r6 = (r27 and 1.0 or 0.0)
			r27 = fma(r21, (-0.44231998920440674), 0.44231998920440674)
			r28 = (r20 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r21, (-0.44231998920440674), 0.44231998920440674)
			r30 = (r20 > 0.0)
			r20 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r24)
			r31 = fma(r21, r30, r21)
			r21 = (r12 * 0)
			r12 = (r1 * (-0.036525840746621956))
			r30 = fma(r10, 0.088969690314118291, 0.97064000368118286)
			r32 = fma(r10, 0.088969690314118291, 0.97064000368118286)
			r33 = fma(r10, 0.088969690314118291, 0.97064000368118286)
			r10 = (0.0 - r26)
			r26 = (r10 + r6)
			r6 = (r3 >= 0.38999998569488525)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r7 * 0)
			r7 = fma(r21, 2.0, 0.34906584024429321)
			r21 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = fma(r17, r31, r25)
			r17 = (0.0 - r29)
			r29 = (r17 + r20)
			r17 = exp2(r12)
			r12 = (r3 >= 0.67000001668930054)
			r20 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r10)
			r25 = fma(r24, r12, r24)
			r24 = fma(r19, r31, r28)
			r19 = (r5 * 0)
			r5 = fma(r18, r31, r27)
			r18 = (r16 * 0)
			r16 = (0.0 - r20)
			r31 = fma(r10, r16, r10)
			r16 = fma(r13, r25, r36)
			r13 = fma(r15, r25, r24)
			r24 = fma(r19, 2.0, 0)
			r19 = fma(r14, r25, r5)
			r14 = A.ScaleAttr[2]
			r5 = fma(r6, 2.0, 0)
			r6 = (r26 * 0)
			r26 = fma(r17, (-40.000038147009036), 40.000038147009036)
			r17 = fma(r9, r31, r16)
			r16 = A.ScaleAttr[3]
			r9 = (r29 * 0)
			r29 = fma(r22, r31, r19)
			r22 = fma(r23, r31, r13)
			r13 = A.ScaleAttr[4]
			r31 = (r7 * r6)
			r23 = (r5 * r18)
			r19 = (r24 * r9)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r6 * r21)
			r6 = (r9 * r34)
			r9 = fma(r31, (-2.0), r7)
			r7 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r36 = fma(r23, (-2.0), r5)
			r23 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r1 = (0.0 - r3)
			r28 = fma(r20, r1, r20)
			r1 = fma(r25, (-2.0), r21)
			r21 = fma(r6, (-2.0), r34)
			r34 = (r18 * r35)
			r18 = (r4 + (-0.5))
			r4 = (r27 * r27)
			r6 = fma(r30, r28, r17)
			r30 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = fma(r34, (-2.0), r35)
			r35 = fma(r18, 6.2831854820251465, r1)
			r18 = (r4 * 0)
			r4 = fma(r32, r28, r29)
			r32 = fma(r33, r28, r22)
			r28 = fma(r19, (-2.0), r24)
			r19 = fma(r30, 6.2831854820251465, r21)
			r30 = fma(r2, 6.2831854820251465, r11)
			r11 = (r18 * 0.5)
			r2 = (r11 * 1)
			r11 = (r18 * 0.5)
			r21 = (r11 * 0)
			r11 = fma(r9, r26, r35)
			r35 = (r18 * 0.5)
			r18 = (r35 * 0)
			r35 = fma(r36, r26, r30)
			r36 = fma(r3, 1, r6)
			r6 = fma(r3, 1, r4)
			r4 = fma(r3, 1, r32)
			r32 = fma(r28, r26, r19)
			r19 = fma(r27, r7, r18)
			r7 = sin(r11)
			r18 = cos(r11)
			r11 = (r6 * r14)
			r6 = cos(r35)
			r14 = sin(r35)
			r35 = fma(r27, r31, r2)
			K[24] = sin(r32)
			r31 = (r4 * r16)
			r4 = cos(r32)
			r32 = (r8 * r36)
			K[20] = (r11 * D[3][3])
			r11 = fma(r27, r15, r21)
			r21 = fma(r19, r13, r23)
			r19 = fma(r35, r13, r5)
			K[30] = (r31 * D[3][4])
			K[25] = (r32 * D[3][2])
			r32 = (r7 * r6)
			r31 = (r14 * r18)
			r35 = (r7 * r14)
			r5 = (r18 * r6)
			r23 = fma(r11, r13, r10)
			K[13] = (r6 * r4)
			r6 = (0.0 - r31)
			K[11] = fma(K[24], r32, r6)
			K[16] = fma(K[24], r35, r5)
			K[15] = fma(K[24], r5, r35)
			K[14] = (r7 * r4)
			K[18] = (r14 * r4)
			r14 = (0.0 - r32)
			K[17] = fma(K[24], r31, r14)
			K[19] = (r18 * r4)
			r4 = (r21 * D[5][1])
			r18 = (r21 * D[6][1])
			r31 = (r21 * D[4][1])
			r21 = fma(r19, D[6][2], r18)
			r18 = fma(r19, D[5][2], r4)
			r4 = fma(r19, D[4][2], r31)
			r31 = fma(r23, D[5][3], r18)
			r18 = fma(r23, D[4][3], r4)
			K[22] = (r31 + D[5][4])
			r31 = fma(r23, D[6][3], r21)
			K[21] = (r18 + D[4][4])
			K[26] = (r31 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-2), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r8)
			r8 = (K[25] * r6)
			r6 = (K[30] * r7)
			r7 = (r5 * K[11])
			r9 = (r5 * K[16])
			r10 = (r5 * K[14])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[13], r7)
			r7 = fma(r8, K[18], r9)
			r9 = (0.0 - r8)
			r12 = fma(K[24], r9, r10)
			r9 = fma(0.0, r8, r11)
			r11 = fma(K[15], r6, r5)
			r5 = fma(K[17], r6, r7)
			r7 = fma(K[19], r6, r12)
			r12 = fma(0.0, r6, r9)
			r6 = (0.0 + r11)
			r11 = (0.0 + r5)
			r5 = (0.0 + r7)
			r7 = (r6 * K[29])
			r9 = (r6 * K[8])
			r8 = (r6 * K[27])
			r6 = (r12 + 1.0)
			r12 = fma(r11, K[23], r7)
			r7 = fma(r11, K[7], r9)
			r9 = fma(r11, K[10], r8)
			r8 = fma(r5, K[28], r12)
			r12 = fma(r5, K[12], r7)
			r7 = fma(r5, K[9], r9)
			r9 = fma(K[21], r6, r8)
			r8 = fma(K[22], r6, r12)
			r12 = fma(K[26], r6, r7)
			r6 = (r9 * W[11][1])
			r7 = (r9 * W[9][1])
			r5 = (r9 * W[8][1])
			r11 = (r9 * W[10][1])
			r9 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[8][2], r5)
			r5 = fma(r8, W[10][2], r11)
			r8 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[9][3], r6)
			r6 = fma(r12, W[8][3], r7)
			r7 = fma(r12, W[10][3], r5)
			r12 = (r8 + W[11][4])
			r8 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r6 = (r7 + W[10][4])
			r3 = r9
			r4 = r8
			r1 = r6
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

