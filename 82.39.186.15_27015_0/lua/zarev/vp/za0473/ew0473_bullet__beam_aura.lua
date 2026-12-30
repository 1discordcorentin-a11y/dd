-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__beam_aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.ScaleAttr[4]
			r2 = (r3 + 0)
			r6 = fma(r2, 1.4072857737231008, 0.20000000298023224)
			r7 = fma(r2, 10.785714171674787, 0)
			r8 = (r3 + (-0.14000000059604645))
			r9 = fma(r2, 1.4072857737231008, 0.20000000298023224)
			r2 = (r3 + (-0.2800000011920929))
			r10 = (r3 + (-0.38999998569488525))
			r11 = fma(7.357142621461227, r8, 1.5099999904632568)
			r12 = fma(0.37842839795168637, r8, 0.39702001214027405)
			r13 = fma(0, r2, 0.44999998807907104)
			r14 = fma(0.37842839795168637, r8, 0.39702001214027405)
			r8 = fma(0, r2, 0.44999998807907104)
			r15 = fma(0, r10, 2.5399999618530273)
			r16 = fma(0, r2, 2.5399999618530273)
			r2 = fma((-1.8888887509151797), r10, 0.44999998807907104)
			r17 = fma((-1.8888887509151797), r10, 0.44999998807907104)
			r10 = (r3 + (-0.56999999284744263))
			r18 = (r3 >= 0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.14000000059604645)
			r20 = (r18 and 1.0 or 0.0)
			r18 = fma(r10, (-0.25581394784704559), 0.10999999940395355)
			r21 = fma(r10, 0, 2.5399999618530273)
			r22 = fma(r10, (-0.25581394784704559), 0.10999999940395355)
			r10 = fma(r19, 0, 0)
			r23 = (0.0 - r20)
			r24 = fma(r19, r23, r19)
			r23 = fma(r19, (-0.20000000298023224), 0.20000000298023224)
			r25 = (r3 >= 0.2800000011920929)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r19, (-0.20000000298023224), 0.20000000298023224)
			r19 = fma(r7, r24, r10)
			r7 = fma(r6, r24, r23)
			r6 = (0.0 - r26)
			r23 = fma(r20, r6, r20)
			r6 = fma(r9, r24, r25)
			r9 = (r3 >= 0.38999998569488525)
			r24 = (r9 and 1.0 or 0.0)
			r9 = fma(r11, r23, r19)
			r19 = fma(r12, r23, r7)
			r7 = (0.0 - r24)
			r12 = fma(r26, r7, r26)
			r7 = fma(r14, r23, r6)
			r23 = fma(r13, r12, r19)
			r13 = fma(r16, r12, r9)
			r16 = (r3 >= 0.56999999284744263)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r9)
			r19 = fma(r24, r16, r24)
			r16 = fma(r8, r12, r7)
			r8 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r24 = fma(r2, r19, r23)
			r23 = fma(r15, r19, r13)
			r15 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r14 = (r1 + D[2][4])
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = fma(r17, r19, r16)
			r19 = (r14 * r14)
			r16 = (0.0 - r3)
			r17 = fma(r9, r16, r9)
			r16 = (r19 * 0)
			r19 = fma(r18, r17, r24)
			r18 = fma(r21, r17, r23)
			r23 = fma(r22, r17, r6)
			r17 = (r16 * 0.5)
			r22 = (r17 * 0)
			r17 = (r16 * 0.5)
			r6 = (r17 * (-1))
			r17 = (r16 * 0.5)
			r16 = (r17 * 0)
			r17 = A.ScaleAttr[2]
			r21 = fma(r14, r8, r22)
			r22 = fma(r14, r7, r6)
			r6 = A.ScaleAttr[3]
			r24 = fma(r3, 0, r19)
			r19 = fma(r3, 2.5399999618530273, r18)
			r18 = fma(r14, r12, r16)
			r14 = fma(r3, 0, r23)
			r23 = A.EmtMat2Attr[1]
			r3 = A.EmtMat2Attr[2]
			r16 = A.EmtMat2Attr[3]
			r9 = fma(r21, r5, r15)
			r15 = fma(r22, r5, r13)
			r13 = A.EmtMat0Attr[1]
			r26 = A.EmtMat0Attr[2]
			r11 = A.EmtMat0Attr[3]
			r25 = fma(r18, r5, r2)
			r5 = A.EmtMat1Attr[1]
			r2 = A.EmtMat1Attr[2]
			r20 = A.EmtMat1Attr[3]
			r10 = (r1 * r1)
			r27 = (r4 * r24)
			r4 = (r19 * r17)
			r19 = (r10 * 0)
			r10 = (r14 * r6)
			r6 = (r9 * r23)
			r14 = (r19 * 0.5)
			r17 = (r14 * (-1))
			r14 = (r19 * 0.5)
			r24 = (r14 * 0)
			r14 = (r9 * r13)
			r28 = (r19 * 0.5)
			r19 = (r28 * 0)
			r28 = (r9 * r5)
			r9 = (r1 < 0.0010000000474974513)
			K[16] = (r27 * D[3][2])
			K[15] = (r10 * D[3][4])
			r10 = fma(r15, r26, r14)
			r14 = fma(r1, r7, r17)
			r17 = fma(r15, r3, r6)
			r6 = fma(r15, r2, r28)
			r15 = fma(r1, r12, r24)
			r24 = fma(r1, r8, r19)
			r19 = r24
			r24 = r14
			r14 = r15
			if r9 then
				r9 = (r8 * r8)
				r15 = fma(r7, r7, r9)
				r9 = fma(r12, r12, r15)
				r15 = rsq(r9)
				r9 = (r15 * r8)
				r8 = (r15 * r7)
				r7 = (r15 * r12)
				r15 = fma(r9, (-0.0010000000474974513), r21)
				r9 = fma(r8, (-0.0010000000474974513), r22)
				r8 = fma(r7, (-0.0010000000474974513), r18)
				r19 = r15
				r24 = r9
				r14 = r8
			end
			r8 = (0.0 - r19)
			r19 = (r21 + r8)
			r8 = fma(r25, r16, r17)
			r17 = fma(r25, r11, r10)
			r10 = fma(r25, r20, r6)
			r6 = (0.0 - r24)
			r24 = (r22 + r6)
			r6 = (r19 * r13)
			r25 = (r19 * r23)
			r9 = (r19 * r5)
			r19 = (0.0 - r14)
			r14 = (r18 + r19)
			r19 = fma(r24, r26, r6)
			r6 = fma(r24, r3, r25)
			r25 = fma(r24, r2, r9)
			r24 = fma(r14, r11, r19)
			r19 = fma(r14, r16, r6)
			r6 = fma(r14, r20, r25)
			r14 = (0.0 + r24)
			r24 = (0.0 + r6)
			r6 = (0.0 + r19)
			r19 = (r14 * r14)
			r25 = fma(r24, r24, r19)
			K[17] = (r4 * D[3][3])
			r4 = fma(r6, r6, r25)
			r25 = sqrt(r4)
			r4 = (r25 < 0.0010000000474974513)
			r25 = r14
			r14 = r24
			r24 = r6
			if r4 then
				r4 = (r21 * r23)
				r23 = (r21 * r5)
				r5 = (r21 * r13)
				r21 = fma(r22, r3, r4)
				r3 = fma(r22, r2, r23)
				r2 = fma(r22, r26, r5)
				r5 = fma(r18, r16, r21)
				r16 = fma(r18, r20, r3)
				r3 = fma(r18, r11, r2)
				r2 = (0.0 + r5)
				r5 = (0.0 + r16)
				r16 = (0.0 + r3)
				r25 = r16
				r14 = r5
				r24 = r2
			end
			r2 = (r25 * r25)
			r5 = fma(r14, r14, r2)
			r2 = fma(r24, r24, r5)
			r5 = rsq(r2)
			K[8] = (r5 * r14)
			K[18] = (r5 * r24)
			r24 = (0.0 - W[16][3])
			r14 = (K[8] * r24)
			K[20] = (r5 * r25)
			r25 = (0.0 - W[16][1])
			r5 = (K[18] * r25)
			r25 = (0.0 - W[16][2])
			r24 = (0.0 - r14)
			r14 = fma(K[18], r25, r24)
			r24 = (0.0 - W[16][2])
			r25 = (K[20] * r24)
			r24 = (0.0 - W[16][3])
			r2 = (0.0 - r5)
			r5 = fma(K[20], r24, r2)
			r24 = (r14 * r14)
			r2 = (0.0 - W[16][1])
			r16 = (0.0 - r25)
			r25 = fma(K[8], r2, r16)
			r16 = fma(r5, r5, r24)
			r24 = fma(r25, r25, r16)
			r16 = rsq(r24)
			K[10] = (r25 * r16)
			K[7] = (r14 * r16)
			K[21] = (r5 * r16)
			r16 = (K[8] * K[10])
			r5 = (0.0 - r16)
			K[19] = fma(K[18], K[21], r5)
			r5 = (K[20] * K[21])
			r16 = (K[18] * K[7])
			r14 = (0.0 - r5)
			K[13] = fma(K[8], K[7], r14)
			r14 = (0.0 - r16)
			K[9] = fma(K[20], K[10], r14)
			K[14] = (r17 + D[4][4])
			K[12] = (r10 + D[5][4])
			K[11] = (r8 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-2.0999999046325684), r6)
			r6 = (K[16] * r8)
			r8 = (K[15] * r7)
			r7 = (K[17] * r5)
			r5 = (K[8] * r7)
			r9 = (K[20] * r7)
			r10 = (K[18] * r7)
			r7 = fma(K[21], r6, r5)
			r5 = fma(K[7], r6, r9)
			r9 = fma(K[10], r6, r10)
			r10 = fma(K[19], r8, r5)
			r5 = fma(K[9], r8, r7)
			r7 = (r10 + K[14])
			r10 = fma(K[13], r8, r9)
			r9 = (0.0 + r7)
			r7 = (r5 + K[12])
			r5 = (r10 + K[11])
			r10 = (r9 * W[0][1])
			r8 = (0.0 + r7)
			r7 = (0.0 + r5)
			r5 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r11 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r5)
			r5 = fma(r8, W[2][2], r6)
			r6 = fma(r7, W[0][3], r11)
			r11 = (r9 * W[3][1])
			r12 = fma(r7, W[1][3], r10)
			r10 = fma(r7, W[2][3], r5)
			r5 = (r6 + W[0][4])
			r6 = fma(r8, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r5 * W[7][1])
			r13 = fma(r7, W[3][3], r6)
			r6 = (r12 + 0)
			r12 = fma(r11, W[7][2], r10)
			r10 = (r5 * W[6][1])
			r5 = (r9 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r6, W[7][3], r12)
			r12 = fma(r11, W[6][2], r10)
			r10 = (r9 * W[8][1])
			r11 = fma(r8, W[9][2], r5)
			r5 = (r9 * W[11][1])
			r9 = fma(r14, W[7][4], r13)
			r13 = fma(r6, W[6][3], r12)
			r12 = (1.0 / r9)
			r9 = fma(r8, W[8][2], r10)
			r10 = fma(r7, W[9][3], r11)
			r11 = fma(r8, W[11][2], r5)
			r8 = fma(r14, W[6][4], r13)
			r14 = fma(r7, W[8][3], r9)
			r9 = (r10 + W[9][4])
			r10 = fma(r7, W[11][3], r11)
			r11 = (r14 + W[8][4])
			r14 = (r8 * r12)
			r8 = (r10 + W[11][4])
			r10 = (r14 * r8)
			r3 = r11
			r4 = r9
			r1 = r10
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

